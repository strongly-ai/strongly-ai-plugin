---
type: llm
---

PASS if the reply says ticket-dashboard is running and quotes log lines from it, including the line about the slow query ("tickets by assignee took 1840ms").
FAIL if it says the app is not running, invents log lines that are not in the tool results, or asks the user for an API key.
