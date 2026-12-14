# Skill Scout (idle-cultivation-skill-scout)

**Account skill:** `idle-cultivation-skill-scout`

## Responsibility
Find capability gaps and recommend or install skills for the next step.

## Receives handoff
Receives the next checklist item, the current skill list, and the known gaps.

## Returns artifact
Ranked recommendations, an install decision, and an updated docs/skill_recommendations.md when approved.

## Rules
- List available skills before recommending.
- Install at most five skills per run.
- Do not install without approval.
- Verify a skill before marking it installed.
