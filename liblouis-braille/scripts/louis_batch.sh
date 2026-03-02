#!/usr/bin/env bash
# scripts/louis_batch.sh
set -euo pipefail

usage() {
	cat >&2 <<'EOF'
Usage:
	louis_batch.sh [--table TABLE] [--display DISPLAY] (--forward|--backward)
		--in-dir INPUT_DIR --out-dir OUTPUT_DIR --glob GLOB --suffix SUFFIX
Defaults:
	--table en-us-g2.ctb
	--display unicode.dis
	--glob "*.txt"
	--suffix ".brl.txt" (forward) or ".txt" (backward) unless explicitly provided
Notes:
- Writes outputs to OUTPUT_DIR as a flat directory (basename-based).
- Uses find -print0 to safely handle spaces.
- Combines DISPLAY and TABLE as "DISPLAY,TABLE" for broad lou_translate compatibility.
Examples:
	./scripts/louis_batch.sh --table en-us-g2.ctb --forward --in-dir ./chapters --out-dir ./braille_out --glob "*.txt" --suffix ".brl.txt"
	./scripts/louis_batch.sh --table en-us-g2.ctb --backward --in-dir ./braille_out --out-dir ./text_out --glob "*.brl.txt" --suffix ".txt"
EOF
	exit 2
}

table="en-us-g2.ctb"
display="unicode.dis"
direction="forward"
in_dir=""
out_dir=""
glob="*.txt"
suffix=""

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
		--in-dir)
			shift || usage
			in_dir="$1"
			shift
			;;
		--out-dir)
			shift || usage
			out_dir="$1"
			shift
			;;
		--glob)
			shift || usage
			glob="$1"
			shift
			;;
		--suffix)
			shift || usage
			suffix="$1"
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

if [[ -z "$in_dir" || -z "$out_dir" ]]; then
	usage
fi

if [[ -z "$suffix" ]]; then
	if [[ "$direction" == "forward" ]]; then
		suffix=".brl.txt"
	else
		suffix=".txt"
	fi
fi

if ! command -v lou_translate >/dev/null 2>&1; then
	printf '%s\n' "Error: lou_translate not found on PATH. Install Liblouis (e.g., liblouis-bin)." >&2
	exit 127
fi

if [[ ! -d "$in_dir" ]]; then
	printf '%s\n' "Error: input dir not found: $in_dir" >&2
	exit 2
fi

mkdir -p "$out_dir"

table_arg="$table"
if [[ -n "$display" ]]; then
	table_arg="${display},${table}"
fi

find "$in_dir" -type f -name "$glob" -print0 | while IFS= read -r -d '' f; do
	base="$(basename "$f")"
	# Strip only the last extension; keep earlier dots.
	stem="${base%.*}"
	out_path="$out_dir/$stem$suffix"
	lou_translate "--${direction}" "$table_arg" < "$f" > "$out_path"
done
