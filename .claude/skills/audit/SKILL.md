---
name: audit
description: Runs a comprehensive code audit of the project. Checks cross-file consistency, finds bugs, validates signal connections, and identifies missing files.
allowed-tools: Read, Glob, Grep, Bash
---

# Code Audit Skill

Run a comprehensive audit of the BrainSical Run codebase.

## Audit Checklist

1. **File Inventory**
   - List all .gd and .tscn files with line counts
   - Identify any new files since last audit
   - Flag empty directories that should have content

2. **Cross-File Consistency**
   - Verify all `class_name` references resolve to existing scripts
   - Verify all `preload()` and `load()` paths point to existing files
   - Verify all `@onready` node paths match .tscn scene trees
   - Verify all EventBus signal emissions have matching declarations

3. **Signal Health**
   - List signals that are declared but never emitted
   - List signals that are emitted but never connected
   - Verify signal parameter types match between emit and connect

4. **Code Quality**
   - Find TODOs, FIXMEs, and HACKs
   - Check for hardcoded values that should be @export
   - Identify unused variables or functions
   - Look for potential null reference errors

5. **Asset References**
   - Check if referenced audio files exist
   - Check if referenced textures/models exist
   - List missing assets that would cause runtime warnings

6. **Report Format**
   Output a structured report with:
   - Summary statistics
   - Issues sorted by severity (CRITICAL, HIGH, MEDIUM, LOW)
   - Recommendations for each issue
