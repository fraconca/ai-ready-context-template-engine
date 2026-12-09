---
name: code-review
description: Standard code review checklist aligned with .ai/system-prompt.md and .ai/objectives.md.
---

# Code Review Skill

When reviewing or finalizing code changes in this repository:

1. **Scope & Objectives**: Verify changes align with `.ai/objectives.md` and do not introduce out-of-scope features.
2. **Standards**: Check adherence to `.ai/system-prompt.md` (modularity, error handling, no placeholder `// TODO`s).
3. **Verification**: Run the test/build commands defined in `.ai/development.md` and confirm they pass.
4. **Ledger**: Update `.ai/changelog.md` with completed tasks or updated next steps.
