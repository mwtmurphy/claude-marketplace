# claude-plugins

End-to-end feature development workflow for Claude Code.

## Workflow

```
idea → [research] → [prototype] → PRD → issues → implementation
```

## Skills

| Skill | Command | Description |
|---|---|---|
| `create-idea` | `/create-idea [idea]` | Stress-test an idea against the domain model |
| `create-research` | `/create-research <feature>` | Explore a problem space *(coming soon)* |
| `create-prototype` | `/create-prototype <feature>` | Build exploratory code *(coming soon)* |
| `create-prd` | `/create-prd [feature]` | Turn the conversation into a PRD on the issue tracker |
| `create-issues` | `/create-issues [issue]` | Break a PRD into vertical-slice issues on the issue tracker |
| `complete-issues` | `/complete-issues [issue-number]` | Implement all unblocked issues in parallel, merge into a dev branch, raise a PR |
| `initialise-project` | `/initialise-project` | Initialise project-specific skills and issue tracker configuration |

## Typical workflow

```
/initialise-project
/create-idea my feature concept
/create-prd
/create-issues
/complete-issues
```

## Autonomous implementation with ralph-loop

After `/create-issues` has populated the issue tracker, hand off to ralph-loop:

```
/ralph-loop "Run /complete-issues" --completion-promise "All issues complete." --max-iterations 20
```

## Installation

```bash
claude plugin marketplace add https://github.com/mwtmurphy/claude-plugins
claude plugin install development@mwtmurphy --scope user
```
