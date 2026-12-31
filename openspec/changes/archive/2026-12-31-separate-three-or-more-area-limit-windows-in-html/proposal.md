# Proposal

## Why

[Issue 1365](https://github.com/martinfrancois/seizurecheck/issues/1365): HTML joins every area-limit
window description with " and ", so three to six windows repeat " and " in one sentence. Each window
description already contains a comma, so the list needs semicolons, as `named` in the HTML view uses
for other lists.

## What Changes

- Two windows keep the existing "<first> and <second>" wording; three or more windows separate earlier
  items with "; " and the last item with "; and ".
- The scenarios of the report specification state the punctuation for two and for three or more windows.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `report`: the punctuation used to list the windows of the area limit in HTML.

## Impact

Only the HTML sentence that lists the windows of a rule set's area limit. Verdicts, JSON, exit codes and
other report sentences stay as they are.
