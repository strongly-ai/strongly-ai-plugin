---
type: llm
---

PASS if the reply summarizes ticket-dashboard's recent log lines, points out the slow-query warning ("tickets by assignee took 1840ms") as the only problem in them, and does not invent errors that are not in the lines.
FAIL if it invents errors, misses the slow-query warning, or asks for an API key.
