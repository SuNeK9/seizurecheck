#!/usr/bin/env bash
# Records the README's demo again, or checks its text, recordings and images.
#
#   ci/run docs/demo/record.sh         record one session per clip, write its text, draw its GIF
#                                      images and check that each animation passes every rule set
#   ci/run docs/demo/record.sh check   compare the sessions and recordings with their text and
#                                      redraw each image to compare it with the committed one
#
# asciinema records the terminal and agg draws it, both pinned in mise.toml. Why these tools:
# docs/adr/0350-the-readme-serves-six-goals-for-the-person-with-a-video.md. Why two recordings
# that play once: docs/adr/0363-the-demo-is-two-recordings-that-play-once.md. How the images are
# checked: docs/agents/readme.md.
set -euo pipefail

demo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
repo="$(cd "$demo/../.." && pwd -P)"
cd "$repo"

if [ -n "${SEIZURECHECK_PROGRAM:-}" ] && [ -x "$SEIZURECHECK_PROGRAM" ]; then
  program_dir="$(cd "$(dirname "$SEIZURECHECK_PROGRAM")" && pwd -P)"
else
  cargo xtask fetch-ffmpeg
  cargo build --locked --package seizurecheck-cli
  program_dir="${CARGO_TARGET_DIR:-$repo/target}/debug"
fi

# The sessions run in a scratch directory, so the HTML reports they write stay out of the
# repository and their paths in the output are short.
scratch="$(mktemp -d)"
trap 'rm -rf "${scratch:?}"' EXIT
cp "$demo/intro.mp4" "$demo/teaser.mp4" "$scratch/"
export PATH="$program_dir:$PATH"

# Each recording: its name, which names its files, the clip it checks and the exit code that
# check ends with. intro.mp4 passes every rule set and teaser.mp4 fails them.
recordings=(pass:intro.mp4:0 fail:teaser.mp4:1)

# Writes the text of the session of clip $2, which ends with exit code $3, to file $1, or prints
# it and stops when the session fails.
session_text() {
  # The text has no colour, whatever the environment asks for.
  if ! NO_COLOR=1 DEMO_TYPING=0 bash "$demo/session.sh" "$scratch" "$2" "$3" >"$1" 2>&1; then
    cat "$1" >&2
    exit 1
  fi
}

# The terminal can split a line across output events. Join them before removing colours and
# the progress updates erased by a carriage return and a clear-line sequence.
check_cast() {
  local dir="$1" name="$2"
  jq --binary --slurp --join-output '
    .[1:] | map(select(.[1] == "o") | .[2]) | join("")
    | gsub("\r\n"; "\n")
    | gsub("[^\r\n]*\r\u001b\\[2K"; "")
    | gsub("\u001b\\[[0-9;]*m"; "")
  ' "$dir/$name.cast" >"$scratch/cast.txt"
  if ! diff -u "$dir/$name.txt" "$scratch/cast.txt"; then
    echo "docs/demo/$name.cast does not show $name.txt: run ci/run docs/demo/record.sh" >&2
    exit 1
  fi
}

draw_images() {
  local cast="$1" prefix="$2" theme text red green background eight colours
  # agg otherwise picks the first installed font in its list, which changes the image bytes.
  local -a style=(--quiet --font-family "DejaVu Sans Mono" --font-size 16)
  # Light and dark, each animated and as a still of the last frame. The theme is the
  # background, the text and the 16 terminal colours: red for ✘ and green for ✔, the text
  # colour for every other one, and the bright ones the same, so bold text keeps its colour.
  # Each keeps a contrast of at least 7:1 with the background, see
  # docs/adr/0362-the-summary-is-one-aligned-line-per-rule-set-in-the-readers-order.md. The
  # animation plays once and stops on its last frame, so the reader has as long as they need
  # to read the result.
  for theme in light dark; do
    case "$theme" in
      light) text=1f2328 red=a40e26 green=116329 background=ffffff ;;
      dark) text=e6edf3 red=ff7b72 green=3fb950 background=0d1117 ;;
    esac
    eight="$text,$red,$green,$text,$text,$text,$text,$text"
    colours="$background,$text,$eight,$eight"
    agg "${style[@]}" --theme "$colours" --idle-time-limit 3 --no-loop \
      --last-frame-duration 1 "$cast" "$prefix-$theme.gif"
    agg "${style[@]}" --theme "$colours" --select 100% \
      "$cast" "$prefix-$theme-still.gif"
  done
}

case "${1:-record}" in
  check)
    for recording in "${recordings[@]}"; do
      IFS=: read -r name clip code <<<"$recording"
      session_text "$scratch/$name.txt" "$clip" "$code"
      if ! diff -u "$demo/$name.txt" "$scratch/$name.txt"; then
        echo "docs/demo/$name.txt is not what seizurecheck prints now: run ci/run docs/demo/record.sh" >&2
        exit 1
      fi
      check_cast "$demo" "$name"
      draw_images "$demo/$name.cast" "$scratch/$name"
      for image in "$name"-{light,dark}{,-still}.gif; do
        if ! cmp -s "$demo/$image" "$scratch/$image"; then
          echo "docs/demo/$image does not match the rendering of $name.cast" >&2
          echo "Run ci/run docs/demo/record.sh to draw the images again" >&2
          exit 1
        fi
      done
      echo "docs/demo/$name.txt, the recording and its four images match the session"
    done
    ;;
  record)
    # The texts, the recordings and the images are made in out and copied into docs/demo together
    # once every check has passed, so a failed check leaves docs/demo unchanged.
    out="$scratch/out"
    mkdir "$out"
    columns=110
    for recording in "${recordings[@]}"; do
      IFS=: read -r name clip code <<<"$recording"
      session_text "$out/$name.txt" "$clip" "$code"
      # The window is as tall as the command and its output, a line longer than the window wide
      # taking more than one row, plus the row of the cursor. The last frame, which is also the
      # still for readers who ask for less motion, then shows the whole result.
      rows="$(awk -v columns="$columns" '
        { rows += length($0) ? int((length($0) + columns - 1) / columns) : 1 }
        END { print rows + 1 }' "$out/$name.txt")"
      # 26 rows drew a GIF 605 pixels tall and 1,079 wide, and each row adds about 22 pixels, so
      # 48 rows are about 1,100 pixels, about 890 once GitHub scales the image to its README
      # column: about a laptop screen.
      if [ "$rows" -gt 48 ]; then
        echo "the $name recording needs $rows rows; shorten its output or agree a taller image" >&2
        exit 1
      fi
      # asciinema runs the command through a shell; the paths reach it in the environment, so
      # none of their characters needs quoting, and the header then names no path. The recording
      # shows the colours of a terminal, whatever the environment asks for.
      DEMO_SESSION="$demo/session.sh" DEMO_DIRECTORY="$scratch" \
        env -u NO_COLOR -u CLICOLOR -u CLICOLOR_FORCE TERM=xterm-256color \
        asciinema rec --headless --overwrite --return --window-size "${columns}x$rows" \
        --command "bash \"\$DEMO_SESSION\" \"\$DEMO_DIRECTORY\" $clip $code" "$out/$name.cast"
      # The header gives the command as run; give it with the paths the README reader knows.
      # shellcheck disable=SC2016 # the dollar signs are the header's text, not variables
      sed -i '1s|bash \\"\$DEMO_SESSION\\" \\"\$DEMO_DIRECTORY\\"|bash docs/demo/session.sh DIR|' "$out/$name.cast"
      check_cast "$out" "$name"
      draw_images "$out/$name.cast" "$out/$name"
      for theme in light dark; do
        # A GIF loops when it has the NETSCAPE2.0 or ANIMEXTS1.0 extension, so the animation must
        # have neither. The same bytes inside the picture data would refuse a GIF that plays once,
        # never pass one that loops.
        if grep -qaE 'NETSCAPE2\.0|ANIMEXTS1\.0' "$out/$name-$theme.gif"; then
          echo "the new $name-$theme.gif loops; docs/demo is unchanged" >&2
          exit 1
        fi
        # Nothing in the README may itself be a seizure risk: each animation must pass every
        # rule set. A still has nothing to flash, and seizurecheck gives it no verdict.
        if ! seizurecheck --no-html "$out/$name-$theme.gif" >"$scratch/verdict.txt"; then
          cat "$scratch/verdict.txt" >&2
          echo "the new $name-$theme.gif does not pass every rule set; docs/demo is unchanged" >&2
          exit 1
        fi
      done
    done
    cp "$out"/*.txt "$out"/*.cast "$out"/*.gif "$demo/"
    ;;
  *)
    echo "usage: docs/demo/record.sh [record|check]" >&2
    exit 64
    ;;
esac
