---
expect:
  executionId: string
---

{"data":{"_id":"{{input.executionId}}","workflowName":"ticket-digest","status":"failed","triggerType":"schedule","errorMessage":"Node \"Read new tickets\" failed","failedNodes":[{"nodeId":"read-tickets","name":"Read new tickets","type":"postgres-source","error":"connection to tickets-db:5432 refused: password authentication failed for user \"digest\""}],"startedAt":"2026-12-19T02:00:00Z","endedAt":"2026-12-19T02:00:03Z"}}
