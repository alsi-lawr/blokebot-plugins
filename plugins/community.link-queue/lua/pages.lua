local blokebot = require("blokebot")

local function empty_map()
  return {}
end

local function text(value, fallback)
  if value == nil then
    return fallback
  end

  return tostring(value)
end

local function pending_rows()
  local context = blokebot.context.current()
  if type(context) ~= "table" or type(context.hostId) ~= "number" then
    error("current host context is unavailable")
  end
  blokebot.storage.execute(
    [[CREATE TABLE IF NOT EXISTS community_links (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      host_id INTEGER NOT NULL,
      url TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'pending',
      enrichment_status TEXT NOT NULL DEFAULT 'not-configured',
      submitted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
      reviewed_at TEXT,
      published_at TEXT
    )]],
    empty_map()
  )
  return blokebot.storage.query(
    "SELECT id, url, submitted_at FROM community_links WHERE host_id = $host_id AND status = 'pending' ORDER BY id LIMIT 50",
    { host_id = context.hostId }
  )
end

local function queue_sections(rows)
  local sections = {
    {
      kind = "status",
      title = "Link collection is ready",
      description = "HTTPS submissions wait here until an operator reviews them.",
      tone = "info",
    },
  }

  if type(rows) == "table" and type(rows[1]) == "table" then
    local projected = {}
    for _, row in ipairs(rows) do
      table.insert(projected, {
        id = text(row.id, "-"),
        url = text(row.url, "No URL returned by the local adapter"),
        submitted = text(row.submitted_at, "-"),
      })
    end
    table.insert(sections, {
      kind = "table",
      title = "Pending links",
      description = "FIFO order is shown from oldest to newest.",
      columns = {
        { id = "id", label = "ID" },
        { id = "url", label = "URL" },
        { id = "submitted", label = "Submitted" },
      },
      rows = projected,
    })
  else
    table.insert(sections, {
      kind = "status",
      title = "No links are waiting",
      description = "New link commands will appear here.",
      tone = "neutral",
    })
  end

  table.insert(sections, {
    kind = "form",
    title = "Review a link",
    description = "Approve or reject one pending queue item.",
    action = "review-link",
    submitLabel = "Save review",
    fields = {
      {
        id = "link_id",
        label = "Link ID",
        kind = "number",
        required = true,
        help = "Use the ID shown in the pending links table.",
      },
      {
        id = "decision",
        label = "Decision",
        kind = "choice",
        required = true,
        choices = {
          { value = "approved", label = "Approve" },
          { value = "rejected", label = "Reject" },
        },
      },
    },
  })

  return sections
end

---@type CommunityLinkQueuePagesHandlers
local handlers = {
  render_queue = function()
    return {
      version = 1,
      introduction = "This generated page exercises the host UI document contract.",
      sections = queue_sections(pending_rows()),
    }
  end,

  render_publishing = function()
    return {
      version = 1,
      introduction = "This page demonstrates publishing readiness and schedule state.",
      sections = {
        {
          kind = "status",
          title = "Publishing callbacks are ready",
          description = "The host only renders this page after its typed Twitch requirement is ready.",
          tone = "success",
        },
        {
          kind = "list",
          title = "Publishing demonstration",
          description = "The operator-only typed action creates the recurring callback.",
          items = {
            {
              title = "FIFO publishing",
              description = "Each occurrence sends one approved link and marks it published.",
              status = "Ready",
            },
          },
        },
      },
    }
  end,
}

return handlers
