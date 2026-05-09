# feature-dev plugin

End-to-end feature development workflow for Claude Code.

## Skills

| Skill | Command | When to use |
|---|---|---|
| `create-research` | `/create-research <feature>` | Explore a problem space before committing to a direction |
| `create-prototype` | `/create-prototype <feature>` | Build exploratory code to prove feasibility |
| `create-prd` | `/create-prd <feature>` | Write requirements once direction is clear |
| `create-issues` | `/create-issues <feature>` | Decompose a PRD into implementation tasks |
| `complete-issues` | `/complete-issues` | Implement the next issue in TODO.md |

## Typical workflow

```
/create-research user authentication via OAuth
/create-prototype OAuth login flow
/create-prd OAuth authentication feature
/create-issues OAuth authentication feature
/complete-issues
```

## Autonomous implementation with ralph-loop

After `create-issues` has produced a `TODO.md`, hand off to ralph-loop:

```
/ralph-loop "Run /complete-issues" --completion-promise "All issues complete." --max-iterations 20
```

## Output locations

| Skill | Output |
|---|---|
| `create-research` | `docs/research/<feature>.md` |
| `create-prototype` | `prototypes/<feature>/` |
| `create-prd` | `docs/prd/<feature>.md` |
| `create-issues` | `TODO.md` |
| `complete-issues` | Code + git commits |

## Installation

```bash
# Add your marketplace and install
claude plugin marketplace add https://github.com/<you>/<your-marketplace>
claude plugin install feature-dev@<your-marketplace> --scope user
```
