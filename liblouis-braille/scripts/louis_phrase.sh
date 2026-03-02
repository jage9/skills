#!/usr/bin/env bash
# scripts/louis_phrase.sh
set -euo pipefail

usage() {
	cat >&2 <<'EOF'
Usage:
	louis_phrase.sh [--table TABLE] [--display DISPLAY] (--forward|--backward) [--] [TEXT...]
Notes:
- Defaults: --table en-us-g2.ctb, --display unicode.dis, --forward if neither flag is provided.
- Combines DISPLAY and TABLE as "DISPLAY,TABLE" for broad lou_translate compatibility.
- If TEXT is omitted, reads from stdin.
Examples:
	./scripts/louis_phrase.sh --table en-us-g2.ctb --forward "Hello world"
	printf '%s\n' "Hello world" | ./scripts/louis_phrase.sh --table en-us-g2.ctb --forward
EOF
	exit 2
}

table="en-us-g2.ctb"
display="unicode.dis"
direction="forward"

args=()
while [[ $# -gt 0 ]]; do
	case "$1" in
		--table)
			shift || usage
			table="$1"
			shift
			;;
		--display)
			shift || usage
			display="$1"
			shift
			;;
		--forward)
			direction="forward"
			shift
			;;
		--backward)
			direction="backward"
			shift
			;;
		--help|-h)
			usage
			;;
		--)
			shift
			args+=("$@")
			break
			;;
		*)
			args+=("$1")
			shift
			;;
	esac
done

if ! command -v lou_translate >/dev/null 2>&1; then
	printf '%s\n' "Error: lou_translate not found on PATH. Install Liblouis (e.g., liblouis-bin)." >&2
	exit 127
fi

table_arg="$table"
if [[ -n "$display" ]]; then
	table_arg="${display},${table}"
fi

if [[ ${#args[@]} -gt 0 ]]; then
	input="$(printf '%s' "${args[*]}")"
	printf '%s\n' "$input" | lou_translate "--${direction}" "$table_arg"
else
	lou_translate "--${direction}" "$table_arg"
fi
