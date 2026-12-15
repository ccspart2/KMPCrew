# Skills routing

Skills discovered by `/kmpcrew:setup` and confirmed by the user. Re-run `/kmpcrew:setup --skills` after installing skills.

**Tiers do not reduce the cost of installing a skill pack.** Every installed skill's *description* is
loaded into every session regardless of routing. These tiers control which skills an agent reads
**in full**, the cost that scales with pack size.

- **Always**: read in full every session. At most **three per agent**, and only if you cannot name an
  item where reading it would change nothing.
- **On demand**: read only when the trigger fires. The Orchestrator names the fired triggers in each
  plan and prompt, including which skills to skip.

## Always
| Agent | Skill | Source | Why it is always |
|---|---|---|---|
| _none yet_ | | | |

## On demand
| Skill | Source | Route to | Read it when |
|---|---|---|---|
| _none yet_ | | | |

## Not routed
| Skill | Why not |
|---|---|

## Precedence when skills overlap
1. `CLAUDE.md`, never overridden
2. `docs/kmpcrew/PRODUCT.md`, the Non-negotiables
3. The design system (artifact and mirror): this project's visual decisions, already made
4. A Material 3 or platform skill: defines what the system *is*
5. Craft, pattern and library skills: supply judgment and idiom
