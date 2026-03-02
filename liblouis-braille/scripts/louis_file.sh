#!/usr/bin/env bash
# scripts/louis_file.sh
set -euo pipefail

usage() {
	cat >&2 <<'EOF'
Usage:
	louis_file.sh [--table TABLE] [--display DISPLAY] (--forward|--backward) --in INPUT --out OUTPUT
Defaults:
	--table en-us-g2.ctb
	--display unicode.dis
Notes:
	Combines DISPLAY and TABLE as "DISPLAY,TABLE" for broad lou_translate compatibility.
Examples:
	./scripts/louis_file.sh --table en-us-g2.ctb --forward --in input.txt --out output.brl.txt
	./scripts/louis_file.sh --table en-us-g2.ctb --backward --in input.brl.txt --out output.txt
EOF
	exit 2
}

table="en-us-g2.ctb"
display="unicode.dis"
direction="forward"
in_path=""
out_path=""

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
		--in)
			shift || usage
			in_path="$1"
			shift
			;;
		--out)
			shift || usage
			out_path="$1"
			shift
			;;
		--help|-h)
			usage
			;;
		*)
			printf '%s\n' "Unknown arg: $1" >&2
			usage
			;;
	esac
done

if [[ -z "$in_path" || -z "$out_path" ]]; then
	usage
fi

if ! command -v lou_translate >/dev/null 2>&1; then
	printf '%s\n' "Error: lou_translate not found on PATH. Install Liblouis (e.g., liblouis-bin)." >&2
	exit 127
fi

if [[ ! -f "$in_path" ]]; then
	printf '%s\n' "Error: input file not found: $in_path" >&2
	exit 2
fi

out_dir="$(dirname "$out_path")"
mkdir -p "$out_dir"

table_arg="$table"
if [[ -n "$display" ]]; then
	table_arg="${display},${table}"
fi

lou_translate "--${direction}" "$table_arg" < "$in_path" > "$out_path"
