# Documentation Rules

IMPORTANT: After completing any development task that adds, removes, or modifies game features:

1. **PLANS.md** MUST be updated:
   - Update status dashboard numbers
   - Check completed items
   - Update known issues
   - Update "Last Updated" date

2. **USER_GUIDE.md** MUST be updated if:
   - New controls or inputs were added
   - New testable features were added
   - Known limitations were resolved
   - File structure changed

3. **CLAUDE.md** MUST be updated if:
   - New autoloads were added
   - Architecture patterns changed
   - New development commands exist

Use the `/update-docs` skill or the `doc-keeper` subagent to automate this.
