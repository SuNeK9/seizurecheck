# Tasks

## 1. Check the live specs

- [x] 1.1 Compare the shared stages scenario with the HDR test and the flash analysis spec.
- [x] 1.2 Check which rule sets use the viewing condition for flashes and regular patterns.

## 2. Correct the descriptions

- [x] 2.1 Describe both shared stages and the extra stages for the SDR limits.
- [x] 2.2 Update the four purposes.
- [x] 2.3 Run the tests for HDR stages, flash results and pattern viewing distances.
- [x] 2.4 Validate the active change with `openspec validate describe-shared-luminance-stages --strict`.

## Workflow follow-up

Archive the change and run `openspec validate --all --strict`, the wording and decision
record checks and `git diff --check`.
