# Report (chat)

High level, for a person. No file, function, or commit names unless the user asks,
except inside the commands block. Skip empty lines. No fields beyond these.

```
Merged: <n> PRs - <one phrase each>.
Your work: untouched. | <plan>: <what touches it, one line>.
Move to main: clear. | Blocked by <local-only edit>.                (check)
Docs: tree <n> entries, notes fixed: <areas>.                  (apply)
Plan edit offers: <plan>: <edit>.                              (only if a plan is now wrong)
Flag mismatch: <what differs from flagged>.                    (only if found)
Save and clear: <one command per line>.                        (check, only if blocked)
Restore: <one command per line>, run after switching to the working branch and merging the bridge branch into it.   (apply, only if a flagged file is not S)
Cleanup: <one command per line>.                               (apply, after the re-check passes)
```
