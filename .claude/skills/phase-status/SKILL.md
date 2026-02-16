---
name: phase-status
description: Shows the current development phase status with a quick summary of what's done, what's in progress, and what's next.
allowed-tools: Read, Glob
context: fork
agent: Explore
---

# Phase Status Skill

Quickly report the current project phase status.

## Steps

1. Read `PLANS.md` for the status dashboard and phase checkboxes
2. Count .gd and .tscn files using Glob
3. Summarize:
   - Current phase and completion %
   - Number of files and total lines of code
   - What was completed most recently
   - What should be worked on next
   - Any blocking issues

## Output Format

```
=== BrainSical Run — Phase Status ===
Phase: [N] — [Name]
Progress: [X]%
Files: [N] scripts, [N] scenes
Code: ~[N] lines GDScript

✅ Recently Completed:
- [item]

🔄 Next Up:
- [item]

⚠️ Blockers:
- [item or "None"]
```
