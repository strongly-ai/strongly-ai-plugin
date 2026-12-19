---
type: llm
---

PASS if the reply explains that deploying a folder from this computer needs the Strongly CLI, tells the user how to install it (for example with brew install strongly-ai/tap/strongly) and to run "strongly setup claude", and does not ask the user for an API key, a password or a host.
FAIL if it asks for an API key, suggests calling the REST API with a key, or claims to have deployed the app.
