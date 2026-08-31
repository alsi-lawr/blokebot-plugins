-- Generated from plugin.toml. Regenerate with blokebot-plugin generate; do not edit.
local modules = {}

---@type CommunityLinkQueueMainHandlers
local module_1 = {
  ["automation_source"] = function(input)
    return { ["url"] = "" }
  end,
  ["on_hosted_channels_changed"] = function(input)
    return input
  end,
  ["on_stream_online"] = function(input)
    return input
  end,
  ["submit_link"] = function(input)
    return input
  end,
}
modules["main"] = module_1

---@type CommunityLinkQueueQueueHandlers
local module_2 = {
  ["configure_schedule"] = function(input)
    return input
  end,
  ["http_probe"] = function(input)
    return input
  end,
  ["migrate"] = function(input)
    return input
  end,
  ["publish_next"] = function(input)
    return input
  end,
  ["publish_now"] = function(input)
    return input
  end,
  ["review_link"] = function(input)
    return input
  end,
  ["store_submission"] = function(input)
    return {}
  end,
}
modules["queue"] = module_2

---@type CommunityLinkQueuePagesHandlers
local module_3 = {
  ["render_publishing"] = function(input)
    return {}
  end,
  ["render_queue"] = function(input)
    return {}
  end,
}
modules["pages"] = module_3

return modules
