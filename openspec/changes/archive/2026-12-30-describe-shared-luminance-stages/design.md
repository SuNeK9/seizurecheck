# Design

## Context

ITU-R BT.1702-3 and NHK/JBA use the same critical difference for HDR content.
They count transitions within 66 ms and between turning points separately.

## Goals / Non-Goals

Explain the stage counts and the role of the viewing condition in the existing checks.
Keep the limits and the analysis versions unchanged.

## Decisions

Keep both counts in the shared stages scenario. Until a pixel goes above 200 cd/m2,
NHK/JBA needs a second pair of stages with its limits for SDR content. The purposes
name regular patterns and leave the area limits to each rule set's requirements.

## Risks / Trade-offs

The total depends on the brightness of the pixels seen so far. The HDR test checks
both counts with the rule sets in either order.
