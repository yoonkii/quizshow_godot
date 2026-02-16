---
name: update-docs
description: Updates all project documentation (PLANS.md, USER_GUIDE.md) to reflect current project state. Use after completing development tasks.
allowed-tools: Read, Write, Edit, Glob, Grep, Bash, Task
---

# Update Documentation Skill

You must update all project documentation to reflect the current state of the codebase.

## Steps

1. **Audit the codebase** — Use Glob and Grep to find all .gd and .tscn files. Count lines, check for new features, identify changes since last doc update.

2. **Update PLANS.md** — Read the current PLANS.md and update:
   - Status Dashboard table (file counts, line counts, completion %)
   - Check/uncheck completed items in each phase
   - Update "Known Issues" if any were resolved or new ones found
   - Update overall progress percentage
   - Add "Last Updated" date

3. **Update USER_GUIDE.md** — Read the current USER_GUIDE.md and update:
   - Add any new testable features
   - Update controls table if new inputs were added
   - Update "Known Limitations" if any were resolved
   - Update troubleshooting section
   - Update file map if structure changed

4. **Update CLAUDE.md** — If architectural patterns changed, update the project instructions.

5. **Report** — Summarize what was updated.

## Important
- Preserve the existing structure of each document
- Only update sections that need changes
- Keep the "Last Updated" date current
- Do NOT remove future phase plans even if unchanged
