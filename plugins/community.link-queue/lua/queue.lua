local blokebot = require("blokebot")

local links_schema = [[
CREATE TABLE IF NOT EXISTS community_links (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  host_id INTEGER NOT NULL,
  url TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  enrichment_status TEXT NOT NULL DEFAULT 'not-configured',
  submitted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reviewed_at TEXT,
  published_at TEXT
)]]

local schedule_schema = [[
CREATE TABLE IF NOT EXISTS publishing_schedule (
  host_id INTEGER NOT NULL,
  slot TEXT NOT NULL,
  schedule_id TEXT NOT NULL,
  PRIMARY KEY (host_id, slot)
)]]

local function empty_map()
  return {}
end

local function ensure_schema()
  blokebot.storage.execute(links_schema, empty_map())
  blokebot.storage.execute(schedule_schema, empty_map())
end

local function host_id()
  local context = blokebot.context.current()
  if type(context) ~= "table" or type(context.hostId) ~= "number" then
    error("current host context is unavailable")
  end

  return context.hostId
end

local function automation_url(input)
  if type(input) ~= "table" then
    return "https://example.invalid/harness-submission"
  end

  if type(input.inputs) == "table" then
    return input.inputs.url
  end

  return input.url
end

local function action_value(input, name, fallback)
  if type(input) == "table" and input[name] ~= nil then
    return input[name]
  end

  return fallback
end

local queue

local function first_approved_link(host)
  local rows = blokebot.storage.query(
    "SELECT id, url FROM community_links WHERE host_id = $host_id AND status = 'approved' ORDER BY id LIMIT 1",
    { host_id = host }
  )
  if type(rows) ~= "table" or type(rows[1]) ~= "table" then
    return nil
  end

  local row = rows[1]
  if type(row.id) ~= "number" or type(row.url) ~= "string" or not queue.is_https_url(row.url) then
    return nil
  end

  return row
end


local function enrichment_status(url)
  local loaded, settings = pcall(blokebot.settings.installation)
  if not loaded or type(settings) ~= "table" then
    return "settings-unavailable"
  end

  local endpoint = settings["metadata-endpoint"]
  if type(endpoint) ~= "string" or not queue.is_https_url(endpoint) then
    return "not-configured"
  end

  local headers = { ["content-type"] = "text/plain" }
  local token = settings["metadata-token"]
  if type(token) == "string" and #token > 0 then
    headers.authorization = "Bearer " .. token
  end

  local completed, outcome = pcall(blokebot.http.send, {
    method = "POST",
    url = endpoint,
    headers = headers,
    body = url,
  })
  if not completed or type(outcome) ~= "table" then
    return "failed"
  end
  if outcome.kind == "response" then
    return "response-" .. tostring(outcome.status)
  end

  return tostring(outcome.kind or "failed") .. "-" .. tostring(outcome.code or "unknown")
end


---@class CommunityLinkQueueModule: CommunityLinkQueueQueueHandlers
---@field is_https_url fun(url: any): boolean
---@type CommunityLinkQueueModule
queue = {
  is_https_url = function(url)
    return type(url) == "string" and #url <= 2048 and url:match("^https://[^%s]+$") ~= nil
  end,

  migrate = function()
    ensure_schema()
    return "migrated"
  end,

  store_submission = function(input)
    local url = automation_url(input)
    if not queue.is_https_url(url) then
      return { stored = false }
    end

    local host = host_id()
    local enrichment = enrichment_status(url)
    ensure_schema()
    blokebot.storage.execute(
      "INSERT INTO community_links(host_id, url, enrichment_status) VALUES ($host_id, $url, $enrichment_status)",
      { host_id = host, url = url, enrichment_status = enrichment }
    )
    return { stored = true, enrichment = enrichment }
  end,

  review_link = function(input)
    local link_id = tonumber(action_value(input, "link_id", 1))
    local decision = action_value(input, "decision", "approved")
    if link_id == nil or (decision ~= "approved" and decision ~= "rejected") then
      return { reviewed = false }
    end

    local host = host_id()
    ensure_schema()
    local changed = blokebot.storage.execute(
      "UPDATE community_links SET status = $status, reviewed_at = CURRENT_TIMESTAMP WHERE host_id = $host_id AND id = $id AND status = 'pending'",
      { host_id = host, id = link_id, status = decision }
    )
    return { reviewed = changed == 1 }
  end,

  publish_next = function()
    local host = host_id()
    ensure_schema()
    local link = first_approved_link(host)
    if link == nil then
      return { published = false }
    end
    local url = link.url
    if type(url) ~= "string" then
      return { published = false }
    end

    blokebot.chat.send(url)
    blokebot.storage.execute(
      "UPDATE community_links SET status = 'published', published_at = CURRENT_TIMESTAMP WHERE host_id = $host_id AND id = $id AND status = 'approved'",
      { host_id = host, id = link.id }
    )
    return { published = true, url = url }
  end,

  publish_now = function()
    return queue.publish_next()
  end,

  configure_schedule = function(input)
    local host = host_id()
    local feature_settings = blokebot.settings.feature()
    local seconds = tonumber(feature_settings["publish-interval"])
    if seconds == nil or seconds < 60 or seconds > 86400 or seconds % 1 ~= 0 then
      return { configured = false }
    end

    ensure_schema()
    local existing = blokebot.storage.query(
      "SELECT schedule_id FROM publishing_schedule WHERE host_id = $host_id AND slot = 'primary'",
      { host_id = host }
    )
    if
      type(existing) == "table"
      and type(existing[1]) == "table"
      and type(existing[1].schedule_id) == "string"
    then
      pcall(blokebot.schedules.cancel, existing[1].schedule_id)
    end

    local due_at = tostring(os.date("!%Y-%m-%dT%H:%M:%SZ", os.time() + seconds))
    local schedule_id = blokebot.schedules.recurring(
      "publish-approved",
      due_at,
      seconds,
      empty_map()
    )
    blokebot.storage.execute(
      "INSERT OR REPLACE INTO publishing_schedule(host_id, slot, schedule_id) VALUES ($host_id, 'primary', $schedule_id)",
      { host_id = host, schedule_id = schedule_id }
    )
    return { configured = true, schedule_id = schedule_id }
  end,

  http_probe = function(input)
    return { enrichment = enrichment_status("https://example.invalid/submitted") }
  end,

  storage_probe = function()
    local host = host_id()
    ensure_schema()
    return blokebot.storage.query(
      "SELECT COUNT(*) AS count FROM community_links WHERE host_id = $host_id",
      { host_id = host }
    )
  end,

  fail_update_probe = function()
    error("reference update failure")
  end,

  fault_probe = function()
    os.exit(23)
  end,
}

return queue
