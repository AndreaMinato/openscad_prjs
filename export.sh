#!/usr/bin/env bash
# Export pieces to STL with the OpenRSCAD CLI.
#
#   ./export.sh [options]                       every project in the repo
#   ./export.sh [options] <project>             all its variants files
#                                               (or its default piece if none)
#   ./export.sh [options] <project>/variants/<set>.txt
#   ./export.sh [options] <project>/<file>.scad the default piece only
#
# Variants file: one piece per line, "name param=value param=value ...".
# Only the parameters that differ from the .scad defaults are needed.
# Values are OpenSCAD literals: 4, true, "text", [1,2,3] (no spaces).
# "qty=N" is not a parameter, it is only counted in the summary.
# Lines starting with # are comments.
#
# Before rendering every piece is checked: unknown parameter names, values
# of the wrong type (compared with the default in the .scad) and values
# outside slider ranges / dropdown options stop that piece.
#
# Output: <project>/export/<set>/<name>.stl   (default piece: set "default")
#         <project>/images/<name>.png         (with --png)
#
# Options:
#   --only NAME     export only this piece (repeatable)
#   --png           also render a PNG preview of each piece
#   --3mf           write .3mf instead of .stl
#   --jobs N        render N pieces in parallel (default 1)
#   --check         only validate the variants, render nothing
#   --scad FILE     .scad to use (default: the only .scad in <project>)
#
# The CLI is looked up in $OPENRSCAD, then in PATH, then in ~/.local/bin.
# Install: curl -fsSL https://raw.githubusercontent.com/AndreaMinato/openrscad/ci/cli-binaries/scripts/install.sh | OPENRSCAD_REPO=AndreaMinato/openrscad sh


die() { echo "error: $*" >&2; exit 1; }

find_cli() {
    if [ -n "${OPENRSCAD:-}" ]; then echo "$OPENRSCAD"; return 0; fi
    if command -v openrscad >/dev/null 2>&1; then command -v openrscad; return 0; fi
    if [ -x "$HOME/.local/bin/openrscad" ]; then echo "$HOME/.local/bin/openrscad"; return 0; fi
    return 1
}

# ---------------------------------------------------------------------
# Render one piece (called through xargs -P).
# Uses env: CLI, SCAD, OUT, IMG, SETS, PNG, EXT
# ---------------------------------------------------------------------
render_one() {
    name="$1"
    log="$OUT/.log/$name.log"
    sum="$OUT/.log/$name.json"
    rm -f "$sum"
    t0=$(date +%s)
    "$CLI" -p "$SETS" -P "$name" --check-parameters --check-parameter-ranges \
        --summary-file "$sum" -o "$OUT/$name.$EXT" "$SCAD" </dev/null >"$log" 2>&1
    rc=$?
    if [ $rc -eq 0 ] && [ "$PNG" = 1 ]; then
        "$CLI" -p "$SETS" -P "$name" --render --imgsize 1200,900 --viewall --autocenter \
            -q -o "$IMG/$name.png" "$SCAD" </dev/null >>"$log" 2>&1 \
            || echo "  ! $name: PNG preview failed (see $log)"
    fi
    secs=$(( $(date +%s) - t0 ))

    size=""
    if [ $rc -eq 0 ] && [ -s "$sum" ]; then
        # boundingBox [[x0,y0,z0],[x1,y1,z1]] -> "X x Y x Z mm"
        size=$(sed -E 's/.*"boundingBox":\[\[([^]]*)\],\[([^]]*)\]\].*/\1,\2/' "$sum" |
            awk -F, '{ printf "%.1f x %.1f x %.1f mm", $4-$1, $5-$2, $6-$3 }')
    fi
    warn=$(grep -c -i 'warning' "$log")
    if [ $rc -ne 0 ] || [ ! -s "$OUT/$name.$EXT" ]; then
        status=FAIL
        rm -f "$OUT/$name.$EXT"
    elif [ "$warn" -gt 0 ]; then
        status="WARN($warn)"
    else
        status=OK
    fi
    printf '%s|%s|%s\n' "$status" "$secs" "$size" >"$OUT/.log/$name.status"
    printf '  %-22s %-9s %4ss  %s\n' "$name" "$status" "$secs" "$size"
}

if [ "${1:-}" = "--_one" ]; then
    render_one "$2"
    exit 0
fi

# ---------------------------------------------------------------------
# Arguments
# ---------------------------------------------------------------------
ONLY=""; PNG=0; JOBS=1; SCAD=""; TARGET=""; EXT=stl; CHECK=0; MULTI=0
OPTS=()   # options passed on when one call fans out to several exports
while [ $# -gt 0 ]; do
    case "$1" in
        --only)    ONLY="$ONLY $2"; OPTS+=(--only "$2"); shift 2 ;;
        --png)     PNG=1; OPTS+=(--png); shift ;;
        --3mf)     EXT=3mf; OPTS+=(--3mf); shift ;;
        --jobs)    JOBS="$2"; OPTS+=(--jobs "$2"); shift 2 ;;
        --check)   CHECK=1; OPTS+=(--check); shift ;;
        --scad)    SCAD="$2"; OPTS+=(--scad "$2"); shift 2 ;;
        --_multi)  MULTI=1; shift ;;
        -h|--help) sed -n '2,35p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        -*) die "unknown option $1" ;;
        *)  [ -z "$TARGET" ] || die "give only one target (try --help)"
            TARGET="$1"; shift ;;
    esac
done

ROOT="$(cd "$(dirname "$0")" && pwd)"
SELF="$ROOT/$(basename "$0")"

# what to export for a project folder: its variants files, else its .scad
project_targets() {
    dir="${1%/}"
    if ls "$dir"/variants/*.txt >/dev/null 2>&1; then
        ls "$dir"/variants/*.txt
    elif [ -n "$SCAD" ]; then
        echo "$SCAD"
    else
        n=$(ls "$dir"/*.scad 2>/dev/null | wc -l | tr -d ' ')
        [ "$n" = 1 ] || { echo "error: found $n .scad files in $dir, pick one with --scad" >&2; return 1; }
        ls "$dir"/*.scad
    fi
}

# run one export per target and print a total
run_many() {
    total=0; bad=0
    for t in "$@"; do
        total=$((total + 1))
        echo "=== ${t#$ROOT/}"
        "$SELF" ${OPTS[@]+"${OPTS[@]}"} --_multi "$t" || bad=$((bad + 1))
        echo
    done
    echo "=== all done: $total exports, $bad with problems"
    [ $bad -eq 0 ]
}

if [ -z "$TARGET" ] || [ -d "$TARGET" ]; then
    TARGETS=()
    if [ -z "$TARGET" ]; then
        # every top-level folder with a .scad is a project
        for d in "$ROOT"/*/; do
            ls "$d"*.scad >/dev/null 2>&1 || continue
            while read -r t; do TARGETS+=("$t"); done < <(project_targets "$d")
        done
    else
        tmp=$(project_targets "$TARGET") || exit 1
        while read -r t; do TARGETS+=("$t"); done <<EOT
$tmp
EOT
    fi
    [ ${#TARGETS[@]} -gt 0 ] || die "no .scad projects found"
    run_many "${TARGETS[@]}"
    exit $?
fi

[ -f "$TARGET" ] || die "no such file: $TARGET"
TARGET="$(cd "$(dirname "$TARGET")" && pwd)/$(basename "$TARGET")"
case "$TARGET" in
    *.scad)
        # default piece: a one-line variants file with no parameters
        SCAD="$TARGET"
        PROJDIR="$(dirname "$SCAD")"
        SET=default
        TMPD="$(mktemp -d)"
        trap 'rm -rf "$TMPD"' EXIT
        VARFILE="$TMPD/default.txt"
        basename "$SCAD" .scad >"$VARFILE"
        ;;
    *)
        VARFILE="$TARGET"
        SET="$(basename "$VARFILE" .txt)"
        PROJDIR="$(dirname "$VARFILE")"
        [ "$(basename "$PROJDIR")" = variants ] && PROJDIR="$(dirname "$PROJDIR")"
        ;;
esac
PROJECT="$(basename "$PROJDIR")"

if [ -z "$SCAD" ]; then
    n=$(ls "$PROJDIR"/*.scad 2>/dev/null | wc -l | tr -d ' ')
    [ "$n" = 1 ] || die "found $n .scad files in $PROJDIR, pick one with --scad"
    SCAD=$(ls "$PROJDIR"/*.scad)
fi
[ -f "$SCAD" ] || die "no such file: $SCAD"

CLI="$(find_cli)" || die "openrscad CLI not found: install it (see ./export.sh --help) or set OPENRSCAD=/path/to/openrscad"

OUT="$PROJDIR/export/$SET"
IMG="$PROJDIR/images"
mkdir -p "$OUT/.log"
[ "$PNG" = 1 ] && mkdir -p "$IMG"
rm -f "$OUT"/.log/*.status

# ---------------------------------------------------------------------
# Variants -> clean list, type check, OpenSCAD parameter-set JSON
# ---------------------------------------------------------------------
LIST="$OUT/.log/list.txt"
SETS="$OUT/.log/sets.json"
sed 's/#.*//' "$VARFILE" | awk 'NF' >"$LIST.all"
if [ -n "$ONLY" ]; then
    : >"$LIST"
    for o in $ONLY; do
        if ! awk -v n="$o" '$1 == n' "$LIST.all" | grep -q .; then
            [ "$MULTI" = 1 ] && continue
            die "no piece named '$o' in $VARFILE"
        fi
        awk -v n="$o" '$1 == n' "$LIST.all" >>"$LIST"
    done
else
    cp "$LIST.all" "$LIST"
fi
COUNT=$(wc -l <"$LIST" | tr -d ' ')
if [ "$COUNT" -eq 0 ]; then
    [ "$MULTI" = 1 ] && { echo "skipped: no piece named$ONLY here"; exit 0; }
    die "nothing to export"
fi

# Pass 1 reads the top-level defaults of the .scad (name = literal;) to know
# each parameter's type. Pass 2 checks the variants and writes the JSON.
awk -v SETS="$SETS" '
function kind(v) {
    if (v ~ /^-?[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?$/) return "number"
    if (v == "true" || v == "false") return "bool"
    if (v ~ /^".*"$/) return "string"
    if (v ~ /^\[.*\]$/) return "vector"
    return "other"
}
function jesc(s) { gsub(/\\/, "\\\\", s); gsub(/"/, "\\\"", s); return s }
FNR == NR {
    line = $0
    sub(/\/\/.*/, "", line)
    if (match(line, /^[A-Za-z_][A-Za-z0-9_]*[ \t]*=[ \t]*[^;]+;/)) {
        nm = line; sub(/[ \t]*=.*/, "", nm)
        val = line; sub(/^[^=]*=[ \t]*/, "", val); sub(/[ \t]*;.*/, "", val)
        if (!(nm in def)) def[nm] = kind(val)
    }
    next
}
{
    name = $1
    if (name in seen) { printf "error: piece \"%s\" is listed twice\n", name; bad = 1 }
    seen[name] = 1
    body = ""
    for (i = 2; i <= NF; i++) {
        p = index($i, "=")
        if (p < 2) { printf "error: %s: \"%s\" is not name=value\n", name, $i; bad = 1; continue }
        k = substr($i, 1, p - 1); v = substr($i, p + 1)
        if (k == "qty") continue
        if ((k in def) && def[k] != "other" && kind(v) != def[k]) {
            printf "error: %s: %s=%s is not a %s (default in the .scad is a %s)\n", name, k, v, def[k], def[k]
            bad = 1
        }
        if (kind(v) == "string") v = substr(v, 2, length(v) - 2)
        body = body (body == "" ? "" : ", ") "\"" k "\": \"" jesc(v) "\""
    }
    sets = sets (sets == "" ? "" : ",\n") "    \"" jesc(name) "\": {" body "}"
}
END {
    printf "{\n  \"fileFormatVersion\": \"1\",\n  \"parameterSets\": {\n%s\n  }\n}\n", sets > SETS
    exit bad
}' "$SCAD" "$LIST" || die "fix the variants file: $VARFILE"

# names and ranges are checked by the CLI against the Customizer schema
problems=0
while read -r name rest; do
    if ! "$CLI" -p "$SETS" -P "$name" --check-parameters --check-parameter-ranges --check -q "$SCAD" \
        </dev/null >"$OUT/.log/$name.check" 2>&1; then
        grep -E 'PARAMETER ERROR|^Error' "$OUT/.log/$name.check" | grep -v 'parameter-set problem' |
            sed "s/^/error: $name: /"
        problems=$((problems + 1))
    fi
done <"$LIST"
[ $problems -eq 0 ] || die "fix the variants file: $VARFILE"

echo "project : $PROJECT ($(basename "$SCAD"))"
echo "set     : $SET  ($COUNT pieces)"
echo "cli     : $CLI ($("$CLI" --version 2>/dev/null))"
if [ "$CHECK" = 1 ]; then
    echo "check   : all $COUNT pieces are valid"
    exit 0
fi
echo "output  : $OUT"
[ "$PNG" = 1 ] && echo "images  : $IMG"
echo

export CLI SCAD OUT IMG SETS PNG EXT
awk '{print $1}' "$LIST" | tr '\n' '\0' | xargs -0 -n 1 -P "$JOBS" "$0" --_one

# ---------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------
echo
ok=0; fail=0; warned=0; total=0
while read -r name rest; do
    q=$(echo "$rest" | tr ' ' '\n' | sed -n 's/^qty=//p' | head -1)
    [ -n "$q" ] || q=1
    total=$((total + q))
    s=FAIL
    [ -f "$OUT/.log/$name.status" ] && IFS='|' read -r s secs size <"$OUT/.log/$name.status"
    case "$s" in
        OK)    ok=$((ok + 1)) ;;
        WARN*) warned=$((warned + 1))
               echo "CHECK : $name - $(grep -i -m1 'warning' "$OUT/.log/$name.log")" ;;
        *)     fail=$((fail + 1))
               echo "FAILED: $name - $(grep -v '^ECHO' "$OUT/.log/$name.log" | grep -m1 -i 'error')"
               echo "        log: $OUT/.log/$name.log" ;;
    esac
done <"$LIST"
echo "done: $ok ok, $warned with warnings, $fail failed - $total pieces to print in total"
[ $fail -eq 0 ] && [ $warned -eq 0 ]
