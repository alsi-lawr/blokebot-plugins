local queue = require("queue")

local function command_url(input)
  if type(input) ~= "table" then
    return "https://example.invalid/harness-submission"
  end

  local arguments = input.arguments
  if type(arguments) ~= "table" then
    return nil
  end

  return arguments[1]
end

local function submission_emission(url)
  return {
    ["$automationSources"] = {
      {
        definition = "link-submitted",
        outputs = { url = url },
      },
    },
  }
end

return {
  setup = function()
    blokebot.host.call("diagnostics", "log", "information", "community link queue ready")
    return "ready"
  end,

  submit_link = function(input)
    local url = command_url(input)
    if not queue.is_https_url(url) then
      blokebot.host.call("responses", "chat", "Use !link followed by an HTTPS URL.")
      return { accepted = false }
    end

    blokebot.host.call("responses", "chat", "Link submitted for review.")
    return submission_emission(url)
  end,

  on_hosted_channels_changed = function()
    blokebot.host.call("diagnostics", "log", "information", "hosted channels changed")
    return "observed"
  end,

  on_stream_online = function()
    blokebot.host.call("diagnostics", "log", "information", "stream online")
    return "observed"
  end,

  automation_source = function(input)
    return input or {}
  end,
}
