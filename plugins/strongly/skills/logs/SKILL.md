---
name: logs
description: Show and follow a Strongly app's logs and explain any errors in them. Use when the user asks what an app is doing, why it fails, or to watch its logs.
argument-hint: "<app> [seconds]"
---

# Follow a Strongly app's logs

Read the logs of the app named in `$ARGUMENTS`.

1. With the `strongly-local` server connected, call `follow_app_logs` with
   `app` and `seconds` (default 30, at most 300). It returns the recent lines
   and the new ones that arrived while it followed.
2. Without it, call `get_app_logs` on the `strongly` server for the recent
   lines.
3. If the app is not running or the lines show errors, also call
   `get_app_status` and explain the cause: a failed rollout's reason, a crash
   loop, or a missing environment variable or service. Suggest the fix.
4. For logs that never end, tell the user they can run `strongly logs -f <app>`
   in their own terminal.
