# Design

## Context

`window_text` in the HTML view used `Vec::join(" and ")` for every window list, which reads cleanly for
two windows but repeats `" and "` for three to six windows.

## Goals / Non-Goals

**Goals:** Separate comma-bearing window descriptions with semicolons, keeping `"; and "` before the last item
and the existing two-window wording.

**Non-Goals:** No change to verdicts, JSON output, exit codes, or other report sentences.

## Decisions

- Split `other_windows` into `middle` and `last`; append `"; "` before each middle window and
  `"; and "` before the last, or `" and "` when `middle` is empty.

## Risks / Trade-offs

None: the change is limited to punctuation in one HTML sentence.
