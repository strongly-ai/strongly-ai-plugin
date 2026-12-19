---
expect:
  appId: string
---

{"data":{"appId":"{{input.appId}}","status":"running","rollout":{"status":"complete","version":7,"startedAt":"2026-12-18T09:38:00Z","finishedAt":"2026-12-18T09:40:00Z"},"deployment":{"replicas":1,"readyReplicas":1},"pods":[{"name":"ticket-dashboard-7c9d","phase":"Running","restarts":0}]}}
