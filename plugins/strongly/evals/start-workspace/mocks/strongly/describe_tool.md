---
expect:
  name: start_workspace
---

{"name":"start_workspace","title":"Start workspace","description":"Start a stopped workspace. It is starting when this answers; get_workspace shows when it is running.","inputSchema":{"type":"object","properties":{"workspaceId":{"type":"string","description":"Workspace ID"}},"required":["workspaceId"]},"annotations":{"readOnlyHint":false,"destructiveHint":false,"idempotentHint":true,"openWorldHint":false},"callWith":"call_tool"}
