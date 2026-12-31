# Design

## Context

A pixel keeps one run beyond the relaxed tier's limit of ten transitions. When all eleven
places hold runs of the current second, the ring cannot show whether it lost an earlier run.

## Goals / Non-Goals

Explain when the duration starts at the first frame of the second. Keep the counting,
the treatment of pauses and the verdict unchanged.

## Decisions

Use the count at the first frame over the area limit. In both tests a quarter of the frame
changes first. A further pixel reaches seven transitions only when the other pixels have
reached the count under test.

## Risks / Trade-offs

If every pixel changed together, the area would cross the limit at seven transitions.
Checking the warning in both cases ensures the relaxed tier actually decided.
