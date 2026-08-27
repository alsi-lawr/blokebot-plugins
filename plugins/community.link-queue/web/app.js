const protocol = "blokebot.plugin-page";
const version = 1;
const form = document.querySelector("#review-form");
const submit = form?.querySelector("button");
const status = document.querySelector("#bridge-status");
let hostOrigin;
let sessionId;

function showStatus(message) {
  if (status) {
    status.textContent = message;
  }
}

window.addEventListener("message", (event) => {
  const message = event.data;
  if (
    event.source !== window.parent ||
    message === null ||
    typeof message !== "object" ||
    message.protocol !== protocol ||
    message.version !== version
  ) {
    return;
  }

  if (message.kind === "host-ready" && typeof message.sessionId === "string") {
    hostOrigin = event.origin;
    sessionId = message.sessionId;
    if (submit) {
      submit.disabled = false;
    }
    showStatus("Host bridge ready.");
    return;
  }

  if (message.kind === "result" && typeof message.message === "string") {
    showStatus(message.message);
  }
});

form?.addEventListener("submit", (event) => {
  event.preventDefault();
  if (!hostOrigin || !sessionId) {
    return;
  }

  const data = new FormData(form);
  window.parent.postMessage(
    {
      protocol,
      version,
      sessionId,
      messageId: crypto.randomUUID(),
      kind: "action",
      action: "review-link",
      input: {
        link_id: data.get("link-id"),
        decision: data.get("decision"),
      },
    },
    hostOrigin,
  );
  showStatus("Saving review.");
});
