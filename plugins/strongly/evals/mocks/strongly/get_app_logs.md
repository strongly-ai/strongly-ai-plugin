---
expect:
  appId: string
---

{"data":{"appId":"{{input.appId}}","lines":[{"timestamp":"2026-12-19T08:00:01Z","pod":"ticket-dashboard-7c9d","message":"GET /api/tickets?status=open 200 41ms"},{"timestamp":"2026-12-19T08:00:03Z","pod":"ticket-dashboard-7c9d","message":"GET /health 200 2ms"},{"timestamp":"2026-12-19T08:00:07Z","pod":"ticket-dashboard-7c9d","message":"WARN slow query: tickets by assignee took 1840ms"},{"timestamp":"2026-12-19T08:00:09Z","pod":"ticket-dashboard-7c9d","message":"GET /api/tickets/4821 200 18ms"},{"timestamp":"2026-12-19T08:00:12Z","pod":"ticket-dashboard-7c9d","message":"GET /health 200 2ms"}]}}
