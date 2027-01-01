---
name: logs
description: Shows and follows a Strongly app's logs and explains any errors in them.
when_to_use: The user asks what a Strongly app is doing, why it fails or crashes, or to watch or tail its logs.
argument-hint: "<app> [seconds]"
---

# Follow a Strongly app's logs

Read the logs of the app named in `$ARGUMENTS`.

1. Find the app with `list_apps` on the `strongly` server when you only have
   its name.
2. Read its logs:
   - When the `strongly-local` tools (the Strongly CLI's) are listed, call
     `follow_app_logs` with `app` and `seconds` (default 30, at most 300). It
     returns the recent lines and the new ones that arrived while it followed.
   - Otherwise call `get_logs` on the `strongly` server with
     `resourceType: "app"` and the app's id for the recent lines. It does not
     follow new lines; say so if the user asked to watch.
3. If the app is not running or the lines show errors, also call
   `get_app_status` and explain the cause: a failed rollout's reason, a crash
   loop, or a missing environment variable or service. For a failed build, call
   `get_logs` with `resourceType: "app_build"`. Suggest the fix.
4. For logs that never end, tell the user they can run `strongly logs -f <app>`
   in their own terminal (after installing the Strongly CLI:
   https://docs.strongly.ai/docs/ai-tools/cli).
