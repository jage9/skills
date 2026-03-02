# liblouis-braille

Agent skill for translating and back-translating text/files with Liblouis.

## Contents

- `SKILL.md`: Skill metadata and workflow instructions.
- `scripts/louis_phrase.sh`: Phrase/stdin translation wrapper.
- `scripts/louis_file.sh`: Single-file translation wrapper.
- `scripts/louis_batch.sh`: Batch folder translation wrapper.
- `scripts/louis_list_tables.sh`: Table discovery/filter helper.

## Notes

- Requires Linux with `lou_translate` on `PATH` (for example `liblouis-bin`).
- Wrapper scripts use `DISPLAY,TABLE` syntax (for example `en-us-brf.dis,en-us-g2.ctb`) for compatibility across Liblouis versions including 3.29+.
