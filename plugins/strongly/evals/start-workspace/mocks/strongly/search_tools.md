---
expect:
  query: string
---

{"tools":[{"name":"start_workspace","title":"Start workspace","description":"Start a stopped workspace. It is starting when this answers; get_workspace shows when it is running.","inputSchema":{"type":"object","properties":{"workspaceId":{"type":"string","description":"Workspace ID"}},"required":["workspaceId"]},"annotations":{"readOnlyHint":false,"destructiveHint":false,"idempotentHint":true,"openWorldHint":false}},{"name":"stop_workspace","title":"Stop workspace","description":"Stop a running workspace. Open notebooks and terminals end; /workspace and volumes are kept.","inputSchema":{"type":"object","properties":{"workspaceId":{"type":"string","description":"Workspace ID"}},"required":["workspaceId"]},"annotations":{"readOnlyHint":false,"destructiveHint":true,"idempotentHint":true,"openWorldHint":false}}]}
