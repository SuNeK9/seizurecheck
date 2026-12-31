# Proposal

## Why

The NHK/JBA report can list an interpretation for a pixel with exactly 11 transitions while
its explanation excludes that count. A reader could then date the flashing too late.

## What Changes

- State the threshold of 11 or more transitions in the report, ADR 0086 and the requirement.
- Check which interpretation the result lists at 10 and 11 transitions.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `nhk-jba-guideline` specifies when the relaxed tier dates flashing from the start of a second.

## Impact

Only the explanation changes in the report. The analysis and all verdicts stay the same.
