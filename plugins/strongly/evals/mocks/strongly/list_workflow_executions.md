---
expect:
  workflowId: string
---

{"data":[{"_id":"exec-77f2a1","workflowId":"{{input.workflowId}}","workflowName":"ticket-digest","status":"failed","triggerType":"schedule","errorMessage":"Node \"Read new tickets\" failed","progress":{"nodes":"1/4","percentage":25},"durationMs":3120,"startedAt":"2026-12-19T02:00:00Z","endedAt":"2026-12-19T02:00:03Z","createdAt":"2026-12-19T02:00:00Z"},{"_id":"exec-6c01b9","workflowId":"{{input.workflowId}}","workflowName":"ticket-digest","status":"completed","triggerType":"schedule","progress":{"nodes":"4/4","percentage":100},"durationMs":48210,"startedAt":"2026-12-18T02:00:00Z","endedAt":"2026-12-18T02:00:48Z","createdAt":"2026-12-18T02:00:00Z"}],"meta":{"total":2,"limit":50,"nextCursor":null}}
