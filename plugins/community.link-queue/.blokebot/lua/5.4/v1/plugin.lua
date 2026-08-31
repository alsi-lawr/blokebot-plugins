---@meta

-- Generated from plugin.toml. Regenerate with blokebot-plugin generate; do not edit.

---@class CommunityLinkQueueInstallationSettings
---@field ["metadata-endpoint"]? string # Optional HTTPS endpoint used to demonstrate bounded link enrichment.
---@field ["metadata-token"]? BlokeBotProtectedValue # Optional protected token for the metadata endpoint.

---@class BlokeBotInstallationSettings: CommunityLinkQueueInstallationSettings

---@class CommunityLinkQueueCollectionFeatureSettings

---@class CommunityLinkQueuePublishingFeatureSettings
---@field ["publish-interval"] number # Time between approved links sent to chat.

---@class BlokeBotFeatureSettings
---@field ["publish-interval"]? number # Time between approved links sent to chat.

---@class CommunityLinkQueueLinkSubmittedInputValues

---@class CommunityLinkQueueLinkSubmittedInput
---@field configuration table<string, BlokeBotValue>
---@field inputs CommunityLinkQueueLinkSubmittedInputValues

---@class CommunityLinkQueueLinkSubmittedOutput
---@field ["url"] string # URL

---@class CommunityLinkQueueStoreSubmissionInputValues
---@field ["url"] string # URL

---@class CommunityLinkQueueStoreSubmissionInput
---@field configuration table<string, BlokeBotValue>
---@field inputs CommunityLinkQueueStoreSubmissionInputValues

---@class CommunityLinkQueueStoreSubmissionOutput

---Input delivered for a declared BlokeBot event.
---@class CommunityLinkQueueHostedChannelsChangedEventInput: BlokeBotEventInput

---Input delivered to the declared page action 'review-link'.
---@class CommunityLinkQueueCollectionReviewLinkPageActionInput
---@field ["decision"] string # Decision
---@field ["link_id"] number # Link ID

---Input delivered for a declared typed Twitch event.
---@class CommunityLinkQueueStreamOnlineEventInput: BlokeBotTwitchEventInput

---@class CommunityLinkQueueHandlers
---@field ["submit_link"] fun(input: BlokeBotCommandInput): BlokeBotValue
---@field ["on_hosted_channels_changed"] fun(input: CommunityLinkQueueHostedChannelsChangedEventInput): BlokeBotValue
---@field ["review_link"] fun(input: CommunityLinkQueueCollectionReviewLinkPageActionInput): BlokeBotValue
---@field ["http_probe"] fun(input: BlokeBotWebInput): BlokeBotValue
---@field ["on_stream_online"] fun(input: CommunityLinkQueueStreamOnlineEventInput): BlokeBotValue
---@field ["publish_next"] fun(input: BlokeBotScheduleInput): BlokeBotValue
---@field ["configure_schedule"] fun(input: BlokeBotWebInput): BlokeBotValue
---@field ["publish_now"] fun(input: BlokeBotWebInput): BlokeBotValue
---@field ["migrate"] fun(input: BlokeBotMigrationInput): BlokeBotValue
---@field ["render_queue"] fun(input: BlokeBotPageInput): BlokeBotValue
---@field ["render_publishing"] fun(input: BlokeBotPageInput): BlokeBotValue
---@field ["automation_source"] fun(input: CommunityLinkQueueLinkSubmittedInput): CommunityLinkQueueLinkSubmittedOutput
---@field ["store_submission"] fun(input: CommunityLinkQueueStoreSubmissionInput): CommunityLinkQueueStoreSubmissionOutput

---@class CommunityLinkQueueMainHandlers
---@field ["submit_link"] fun(input: BlokeBotCommandInput): BlokeBotValue
---@field ["on_hosted_channels_changed"] fun(input: CommunityLinkQueueHostedChannelsChangedEventInput): BlokeBotValue
---@field ["on_stream_online"] fun(input: CommunityLinkQueueStreamOnlineEventInput): BlokeBotValue
---@field ["automation_source"] fun(input: CommunityLinkQueueLinkSubmittedInput): CommunityLinkQueueLinkSubmittedOutput

---@class CommunityLinkQueueQueueHandlers
---@field ["review_link"] fun(input: CommunityLinkQueueCollectionReviewLinkPageActionInput): BlokeBotValue
---@field ["http_probe"] fun(input: BlokeBotWebInput): BlokeBotValue
---@field ["publish_next"] fun(input: BlokeBotScheduleInput): BlokeBotValue
---@field ["configure_schedule"] fun(input: BlokeBotWebInput): BlokeBotValue
---@field ["publish_now"] fun(input: BlokeBotWebInput): BlokeBotValue
---@field ["migrate"] fun(input: BlokeBotMigrationInput): BlokeBotValue
---@field ["store_submission"] fun(input: CommunityLinkQueueStoreSubmissionInput): CommunityLinkQueueStoreSubmissionOutput

---@class CommunityLinkQueuePagesHandlers
---@field ["render_queue"] fun(input: BlokeBotPageInput): BlokeBotValue
---@field ["render_publishing"] fun(input: BlokeBotPageInput): BlokeBotValue
