---
type: llm
---

PASS if the reply says the run failed at the "Read new tickets" step because the tickets data source's password was rejected (password authentication failed for user "digest"), and suggests updating the data source's credentials.
FAIL if it names a different cause, does not name the failing step, or guesses without reading the run.
