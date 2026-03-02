# skills package (draft)

This repository currently contains one Agent Skill:

- `liblouis-braille` at `.agents/skills/liblouis-braille/`

It is intended to be moved to `jage9/skills` later.

## Install examples (after move)

```bash
# Install entire package
npx skills add jage9/skills

# Install only this skill by name
npx skills add jage9/skills --skill liblouis-braille
```

## Skill summary

`liblouis-braille` provides repeatable Liblouis translation workflows for:

- text -> braille
- braille -> text
- single-file conversion
- batch folder conversion
- BRF output using display-table + translation-table syntax
