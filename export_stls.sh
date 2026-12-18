#!/usr/bin/env bash
set -euo pipefail
# ============================================================================
# Appalachian Mountain Dulcimer Stand (v12.0) - Hardened Exporter v4 (macOS/Linux)
# Usage: ./export_stls.sh [--test-only] [--3mf|--stl] [--dry-run] [custom.scad]
# Env overrides: EXT=stl|3mf  DRY_RUN=0|1  TEST_ONLY=0|1
# ============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXT="${EXT:-stl}"
DRY_RUN="${DRY_RUN:-0}"
TEST_ONLY="${TEST_ONLY:-0}"
SCAD_FILE=""

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --3mf) EXT="3mf"; shift ;;
    --stl) EXT="stl"; shift ;;
    --test-only) TEST_ONLY=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--test-only] [--3mf|--stl] [--dry-run] [file.scad]"
      exit 0 ;;
    *)
      if [ -z "$SCAD_FILE" ]; then SCAD_FILE="$1"; fi
      shift ;;
  esac
done

EXT="${EXT#.}"
EXT="$(printf '%s' "$EXT" | tr '[:upper:]' '[:lower:]')"
if [ "$EXT" != "stl" ] && [ "$EXT" != "3mf" ]; then
  echo "[ERROR] Unsupported export format '${EXT}'. Use stl or 3mf." >&2
  exit 1
fi

if [ -z "$SCAD_FILE" ]; then
  SCAD_FILE="${SCRIPT_DIR}/dulcimer_stand_v12_0_certified_Applecreek_ACD200K.scad"
fi
if [ -d "$SCAD_FILE" ]; then
  echo "[ERROR] '${SCAD_FILE}' is a directory, not a .scad file." >&2
  exit 1
fi
if [ ! -f "$SCAD_FILE" ]; then
  echo "[ERROR] SCAD file not found: $SCAD_FILE" >&2
  exit 1
fi
case "$SCAD_FILE" in
  *.scad|*.SCAD) ;;
  *) echo "[ERROR] Expected a .scad file, got: $SCAD_FILE" >&2; exit 1 ;;
esac

SCAD_NAME="$(basename "${SCAD_FILE%.*}")"
OUT_DIR="${SCRIPT_DIR}/STL_Export_${SCAD_NAME}"
LOG_DIR="${OUT_DIR}/_logs"

if [ -f "${SCAD_FILE%.*}.json" ]; then
  echo "[WARN] Found OpenSCAD preset '${SCAD_NAME}.json'. CLI export does not load .json presets automatically."
fi

if command -v openscad >/dev/null 2>&1; then
  OPENSCAD="$(command -v openscad)"
elif [ -x "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD" ]; then
  OPENSCAD="/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"
else
  echo "[ERROR] OpenSCAD not found. Install OpenSCAD 2021.01+ first." >&2
  exit 1
fi

OPENSCAD_VER="$("$OPENSCAD" --version 2>&1 | head -n 1 || true)"
[ -z "$OPENSCAD_VER" ] && OPENSCAD_VER="Unknown"
BACKEND_ARGS=()
if "$OPENSCAD" --help 2>&1 | grep -qi "Manifold"; then
  BACKEND_ARGS=(--backend=Manifold)
fi

mkdir -p "$OUT_DIR" "$LOG_DIR"
START_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
MANIFEST="${OUT_DIR}/manifest.txt"
{
  echo "Dulcimer Stand v12.0 Export Manifest (Exporter v4)"
  echo "Source: \"${SCAD_FILE}\""
  echo "OpenSCAD: \"${OPENSCAD}\" [\"${OPENSCAD_VER}\"]"
  if [ ${#BACKEND_ARGS[@]} -gt 0 ]; then
    echo "Backend: Manifold (auto-detected)"
  else
    echo "Backend: Default CGAL"
  fi
  echo "Format: .${EXT} | Started: ${START_TIME}"
  echo ""
} > "$MANIFEST"

CORE_OK=0; CORE_FAIL=0; OPT_OK=0; OPT_SKIPPED=0; OPT_WARN=0; STEP_NUM=0
if [ "$TEST_ONLY" = "1" ]; then
  TOTAL_PLATES=2
  CORE_MODES=(rail_and_latch_test rail_only_test)
  OPTIONAL_MODES=()
else
  TOTAL_PLATES=13
  CORE_MODES=(
    rail_and_latch_test
    rail_only_test
    cork_cut_template
    plate_base_only
    plate_spine_and_hardware
    plate_side_left
    plate_side_right
  )
  OPTIONAL_MODES=(
    plate_base_inlays
    plate_spine_inlays
    plate_waist_column
    plate_yoke_inlays
    plate_inlay_left
    plate_inlay_right
  )
fi

SKIP_WAIST=0; SKIP_ACCENTS=0; SKIP_BASE_INLAY=0; SKIP_SIDE_INLAY=0
F_BASE_MARQ=1; F_BASE_PURF=1; F_APRON_TXT=1; F_SIDE_PURF=1; F_SIDE_MOTIF_INLAY=1
grep -Eq '^[[:space:]]*enable_waist_cradle[[:space:]]*=[[:space:]]*false[[:space:]]*;' "$SCAD_FILE" && SKIP_WAIST=1 || true
grep -Eq '^[[:space:]]*enable_column_accents[[:space:]]*=[[:space:]]*false[[:space:]]*;' "$SCAD_FILE" && SKIP_ACCENTS=1 || true
grep -Eq '^[[:space:]]*enable_base_marquetry[[:space:]]*=[[:space:]]*false[[:space:]]*;' "$SCAD_FILE" && F_BASE_MARQ=0 || true
grep -Eq '^[[:space:]]*enable_base_purfling[[:space:]]*=[[:space:]]*false[[:space:]]*;' "$SCAD_FILE" && F_BASE_PURF=0 || true
grep -Eq '^[[:space:]]*apron_text[[:space:]]*=[[:space:]]*""[[:space:]]*;' "$SCAD_FILE" && F_APRON_TXT=0 || true
[ "$F_BASE_MARQ" = "0" ] && [ "$F_BASE_PURF" = "0" ] && [ "$F_APRON_TXT" = "0" ] && SKIP_BASE_INLAY=1
grep -Eq '^[[:space:]]*enable_purfling[[:space:]]*=[[:space:]]*false[[:space:]]*;' "$SCAD_FILE" && F_SIDE_PURF=0 || true
grep -Eq '^[[:space:]]*motif_style[[:space:]]*=[[:space:]]*"blank_hole"' "$SCAD_FILE" && F_SIDE_MOTIF_INLAY=0 || true
grep -Eq '^[[:space:]]*side_motif[[:space:]]*=[[:space:]]*"minimalist"' "$SCAD_FILE" && F_SIDE_MOTIF_INLAY=0 || true
[ "$F_SIDE_PURF" = "0" ] && [ "$F_SIDE_MOTIF_INLAY" = "0" ] && SKIP_SIDE_INLAY=1

MIN_BYTES=0
[ "$EXT" = "stl" ] && MIN_BYTES=84

render_plate() {
  local KIND="$1"
  local M="$2"
  STEP_NUM=$((STEP_NUM + 1))
  local OUT_FILE="${OUT_DIR}/${M}.${EXT}"
  local LOG_FILE="${LOG_DIR}/openscad_${M}.log"
  local PRE_SKIP=0

  if [ "$KIND" = "OPT" ]; then
    case "$M" in
      plate_waist_column) [ "$SKIP_WAIST" = "1" ] && PRE_SKIP=1 ;;
      plate_spine_inlays) [ "$SKIP_ACCENTS" = "1" ] && PRE_SKIP=1 ;;
      plate_yoke_inlays)  if [ "$SKIP_WAIST" = "1" ] || [ "$SKIP_ACCENTS" = "1" ]; then PRE_SKIP=1; fi ;;
      plate_base_inlays)  [ "$SKIP_BASE_INLAY" = "1" ] && PRE_SKIP=1 ;;
      plate_inlay_left|plate_inlay_right) [ "$SKIP_SIDE_INLAY" = "1" ] && PRE_SKIP=1 ;;
    esac
  fi

  if [ "$PRE_SKIP" = "1" ]; then
    rm -f "$OUT_FILE" "$LOG_FILE"
    echo "[${STEP_NUM}/${TOTAL_PLATES}] [SKIP] ${M}.${EXT} (disabled in .scad)"
    echo "[OPT SKIP] ${M}.${EXT} reason=flag_disabled" >> "$MANIFEST"
    OPT_SKIPPED=$((OPT_SKIPPED + 1))
    return 0
  fi

  if [ "$DRY_RUN" = "1" ]; then
    local CMD_STR="\"${OPENSCAD}\" ${BACKEND_ARGS[*]} -o \"${OUT_FILE}\" -D 'view_mode=\"${M}\"' -D 'render_quality=\"export\"' \"${SCAD_FILE}\""
    echo "[${STEP_NUM}/${TOTAL_PLATES}] [DRY]  ${CMD_STR}"
    echo "[DRY] ${CMD_STR}" >> "$MANIFEST"
    if [ "$KIND" = "CORE" ]; then CORE_OK=$((CORE_OK + 1)); else OPT_OK=$((OPT_OK + 1)); fi
    return 0
  fi

  echo "[${STEP_NUM}/${TOTAL_PLATES}] [${KIND}] Rendering ${M}.${EXT} ..."
  rm -f "$OUT_FILE"
  local RC=0
  "$OPENSCAD" "${BACKEND_ARGS[@]}" -o "$OUT_FILE" -D "view_mode=\"${M}\"" -D 'render_quality="export"' "$SCAD_FILE" > "$LOG_FILE" 2>&1 || RC=$?

  local SZ=0
  if [ -f "$OUT_FILE" ]; then
    SZ="$(wc -c < "$OUT_FILE" | tr -d ' ')"
  fi

  if [ "$RC" -ne 0 ] || [ "$SZ" -le "$MIN_BYTES" ]; then
    rm -f "$OUT_FILE"
    if [ "$KIND" = "CORE" ]; then
      CORE_FAIL=$((CORE_FAIL + 1))
      echo "  [ERROR] Core plate ${M}.${EXT} failed (exit=${RC}, size=${SZ}). Log: ${LOG_FILE}" >&2
      grep -Ei 'ERROR:|WARNING:' "$LOG_FILE" >&2 || true
      echo "[CORE FAIL] ${M}.${EXT} exit=${RC} size=${SZ} log=_logs/openscad_${M}.log" >> "$MANIFEST"
      return 1
    else
      if grep -Eqi 'Assertion|assert\(|top level object is empty' "$LOG_FILE"; then
        OPT_SKIPPED=$((OPT_SKIPPED + 1))
        local RSN="assert_guard"
        [ "$RC" -eq 0 ] && RSN="empty_object"
        echo "  [NOTE] ${M}.${EXT} skipped (${RSN})."
        echo "[OPT SKIP] ${M}.${EXT} reason=${RSN}" >> "$MANIFEST"
        return 0
      else
        OPT_WARN=$((OPT_WARN + 1))
        echo "  [WARN] Optional plate ${M}.${EXT} failed (exit=${RC}, size=${SZ}). Log: ${LOG_FILE}" >&2
        grep -Ei 'ERROR:|WARNING:' "$LOG_FILE" >&2 || true
        echo "[OPT WARN] ${M}.${EXT} exit=${RC} size=${SZ} log=_logs/openscad_${M}.log" >> "$MANIFEST"
        return 0
      fi
    fi
  fi

  echo "  [OK]   ${M}.${EXT} (${SZ} bytes)"
  echo "[${KIND} OK] ${M}.${EXT} size=${SZ}" >> "$MANIFEST"
  if [ "$KIND" = "CORE" ]; then CORE_OK=$((CORE_OK + 1)); else OPT_OK=$((OPT_OK + 1)); fi
  return 0
}

ABORT_CORE=0
for M in "${CORE_MODES[@]}"; do
  if ! render_plate "CORE" "$M"; then
    ABORT_CORE=1
    break
  fi
done

if [ "$ABORT_CORE" = "0" ] && [ ${#OPTIONAL_MODES[@]} -gt 0 ]; then
  for M in "${OPTIONAL_MODES[@]}"; do
    render_plate "OPT" "$M"
  done
fi

END_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "============================================================================"
echo "  SUMMARY: CORE_OK=${CORE_OK} CORE_FAIL=${CORE_FAIL} | OPT_OK=${OPT_OK} OPT_SKIPPED=${OPT_SKIPPED} OPT_WARN=${OPT_WARN}"
echo "  Started: ${START_TIME}  Finished: ${END_TIME}"
echo "  Manifest: \"${MANIFEST}\""
echo "============================================================================"
{
  echo ""
  echo "SUMMARY: CORE_OK=${CORE_OK} CORE_FAIL=${CORE_FAIL} OPT_OK=${OPT_OK} OPT_SKIPPED=${OPT_SKIPPED} OPT_WARN=${OPT_WARN}"
  echo "Finished: ${END_TIME}"
} >> "$MANIFEST"

if [ "$CORE_FAIL" -gt 0 ] || [ "$OPT_WARN" -gt 0 ]; then
  exit 1
fi
exit 0
