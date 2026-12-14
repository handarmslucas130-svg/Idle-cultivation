# Balance Designer (idle-cultivation-balance-designer)

**Account skill:** `idle-cultivation-balance-designer`

## Responsibility
Tune costs, multipliers, progression curves, and soft-lock risk.

## Receives handoff
Receives proposed numbers and the current economy from game_manager, helper_service, and economy_service.

## Returns artifact
A balance table, breakpoints, a soft-lock check, and a deterministic regression test.

## Rules
- Compare each new mechanic with at least three neighbours.
- Check the first 10 minutes, one hour, and one day.
- Never hide a failure by weakening an assertion.
