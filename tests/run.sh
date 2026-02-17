#!/bin/sh
set -eu

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
ROOT_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
CASES_DIR="$SCRIPT_DIR/cases"

export TIRENVI_ROOT="$ROOT_DIR"

GREEN='\033[32m'
RED='\033[31m'
BOLD='\033[1m'
RED_BG='\033[41m'
WHITE='\033[37m'
RESET='\033[0m'

UPDATE=0

PATTERNS=""
for arg in "$@"; do
  if [ "$arg" = "--update" ]; then
    UPDATE=1
  else
    PATTERNS="$PATTERNS $arg"
  fi
done

FAILED_FILE=$(mktemp)
trap 'rm -f "$FAILED_FILE"' EXIT

find "$CASES_DIR" -type d -print0 |
while IFS= read -r -d '' d; do

  # runner must be present 
  if [ ! -f "$d/run.sh" ]; then
    continue
  fi

  name=${d#"$CASES_DIR"/}

  # If patterns are provided, only run cases that match at least one pattern
  if [ -n "$PATTERNS" ]; then
    matched=0
    for p in $PATTERNS; do
      case "$name" in
        $p) matched=1 ;;
      esac
    done
    [ "$matched" -eq 1 ] || continue
  fi

  printf "%-40s ... " "$name"

  if (
    cd "$d"
    rm -f diff-*.txt gen.* stdout.txt stderr.txt out-actual

    sh run.sh > stdout.txt 2> stderr.txt

    if [ "$UPDATE" -eq 1 ]; then
      if [ -f out-expected ]; then
        echo "Refusing update: out-expected already exists"
        exit 1
      fi
      mv out-actual out-expected
      exit 0
    fi

    if [ ! -f out-expected ]; then
      echo "Missing out-expected"
      exit 1
    fi

    diff_file="diff-$name.txt"
    diff_file=$(printf '%s' "$diff_file" | tr ' /' '__')
    if diff -u out-expected out-actual > "$diff_file"; then
        rm "$diff_file"
    else
        echo "DIFF FOUND (see $diff_file)"
        exit 1
    fi
  ); then
    if [ "$UPDATE" -eq 1 ]; then
      printf "${GREEN}UPDATED${RESET}\n"
    else
      printf "${GREEN}SUCCESS${RESET}\n"
    fi
  else
    printf "${RED}FAIL${RESET}\n"
    echo "$name" >> "$FAILED_FILE"
  fi
done

if [ -s "$FAILED_FILE" ]; then
  echo
  echo "${BOLD}${RED_BG}${WHITE} FAILED CASES ${RESET}"
  sed 's/^/  - /' "$FAILED_FILE"
  exit 1
fi

echo
echo "${BOLD}${GREEN}ALL TESTS PASSED${RESET}"
