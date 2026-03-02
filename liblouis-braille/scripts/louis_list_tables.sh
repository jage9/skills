#!/usr/bin/env bash
# scripts/louis_list_tables.sh
set -euo pipefail

usage() {
	cat >&2 <<'EOF'
Usage:
	louis_list_tables.sh [--root DIR] [--contains STR]...
Examples:
	./scripts/louis_list_tables.sh
	./scripts/louis_list_tables.sh --contains en --contains g2
	./scripts/louis_list_tables.sh --contains ueb
Notes:
- Lists .ctb, .utb, and .dis files under the root.
- Uses substring filters (case-insensitive) when --contains is provided.
EOF
	exit 2
}

root="/usr/share/liblouis"
filters=()

while [[ $# -gt 0 ]]; do
	case "$1" in
		--root)
			shift || usage
			root="$1"
			shift
			;;
		--contains)
			shift || usage
			filters+=("$1")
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

if [[ ! -d "$root" ]]; then
	# Fall back to a broader search if liblouis dir differs by distro.
	root="/usr/share"
fi

list="$(find "$root" -type f \( -name '*.ctb' -o -name '*.utb' -o -name '*.dis' \) 2>/dev/null | sort)"

if [[ ${#filters[@]} -eq 0 ]]; then
	printf '%s\n' "$list"
	exit 0
fi

# Apply case-insensitive substring filters.
out="$list"
for f in "${filters[@]}"; do
	out="$(printf '%s\n' "$out" | grep -i --fixed-string "$f" || true)"
done

printf '%s\n' "$out"