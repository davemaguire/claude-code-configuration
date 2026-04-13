---
name: propose
description: Implementation research and proposal — explores codebase, researches technology options, and produces a 3-option proposal with recommendation. Use when planning how to build something.
argument-hint: "[what you want to implement]"
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - Grep
  - Agent
  - AskUserQuestion
  - WebSearch
  - WebFetch
  - TaskOutput
---

<objective>
Run a structured implementation research process that combines codebase analysis with external technology research to produce a concrete proposal with 3 options and a clear recommendation.

**What it does:**
1. Scopes the implementation goal through interactive questions
2. Explores the codebase to understand what exists and what's relevant
3. Researches the technology landscape (approaches, libraries, pitfalls)
4. Does a second research pass to fill gaps
5. Synthesizes everything into a proposal with 3 options, pros/cons, and a recommendation
</objective>

<context>
User-provided topic (if any): $ARGUMENTS
</context>

<process>

## Phase 1: Scoping

If $ARGUMENTS is empty or vague, ask the user what they want to implement.

Then ask scoping questions using AskUserQuestion (batch up to 4 at a time):

**Round 1:**
1. **What** — "What exactly do you want to implement or change?" (if not already clear from $ARGUMENTS)
2. **Why** — "What's the motivation? What problem does this solve or what opportunity does it unlock?"
3. **Constraints** — "What constraints should I know about? (e.g., tech stack, timeline, team size, budget, backward compatibility, performance requirements)"
4. **Codebase pointers** — "Any specific files, directories, services, or modules I should focus on? Or should I explore broadly?"

**Round 2:**
5. **Output location** — Suggest `proposals/<topic-slug>/` relative to the current working directory. Let the user override.
6. **Anything else** — "Any other context, prior art, or things you've already considered?"

Create the output directory once confirmed.

## Phase 2: Codebase Exploration

Launch 2-3 Explore agents in parallel using the Agent tool with `run_in_background: true`. Each agent should have a distinct focus based on the scoping answers:

**Suggested agent assignments (adapt based on the specific task):**

- **Agent A: Core Implementation** — Explore the primary codebase area related to the goal. Map out existing architecture, data models, key functions, and integration points. Identify what already exists that could be reused or extended.

- **Agent B: Adjacent Systems** — Explore related systems, APIs, configurations, and infrastructure. Understand how the target area connects to the rest of the system. Look at existing patterns for similar features.

- **Agent C: Tests & Contracts** — Explore existing test patterns, API contracts, configuration schemas, and deployment patterns in the relevant area. Understand how changes would need to be tested and deployed.

Each agent prompt MUST include:
- The specific implementation goal and context from scoping
- Instruction to document findings with file paths and line numbers
- Instruction to note any existing patterns, utilities, or abstractions that are relevant
- Instruction to flag potential challenges or things that would make the implementation harder

Wait for all agents to complete. Then synthesize their findings into:

**`01-codebase-analysis.md`** with:
- Overview of relevant architecture
- Key files and modules (with paths)
- Existing patterns and utilities that can be reused
- Integration points and dependencies
- Current limitations or technical debt relevant to the goal
- Potential challenges identified

## Phase 3: Technology Research (Wave 1)

Launch 2-3 research agents in parallel using the Agent tool with `run_in_background: true`. Each agent uses WebSearch and WebFetch to research different aspects:

**Suggested agent assignments (adapt based on the specific task):**

- **Agent D: Approaches & Patterns** — Research how others solve this problem. Look for architectural patterns, design approaches, and best practices. Find case studies, blog posts, and documentation from teams who've done similar work.

- **Agent E: Tools & Technologies** — Research specific libraries, frameworks, services, and tools that could be used. Compare features, maturity, community support, licensing, and maintenance status. Look at GitHub stars, recent commits, and known issues.

- **Agent F: Pitfalls & Risks** — Research common failure modes, anti-patterns, and gotchas for this type of implementation. Find post-mortems, "lessons learned" posts, and Stack Overflow discussions about what goes wrong.

Each agent prompt MUST include:
- The implementation goal and relevant codebase context from Phase 2
- Instruction to use WebSearch and WebFetch for current sources
- Instruction to include inline citations with URLs
- Instruction to focus on practical, actionable findings (not generic advice)

Wait for all agents to complete. Then synthesize their findings into:

**`02-technology-landscape.md`** with:
- How others approach this problem (with examples and citations)
- Available technologies and tools (with comparisons)
- Common pitfalls and how to avoid them
- Key decision points and trade-offs
- Sources bibliography

## Phase 4: Gap-Fill Research (Wave 2)

Read both `01-codebase-analysis.md` and `02-technology-landscape.md`. Identify:
- Open questions that neither report answered
- Areas where codebase constraints conflict with recommended approaches
- Missing comparisons or evaluations
- Assumptions that need validation

Launch 1-2 targeted research agents to fill these gaps. These agents should:
- Have very specific, focused research questions
- Use both codebase exploration and web research as needed
- Produce concise findings

Update the relevant report files with the new findings (add a "## Additional Findings" section or integrate inline).

## Phase 5: Proposal Synthesis

Launch a synthesis agent that reads both reports and produces:

**`03-proposal.md`** with this structure:

```markdown
# Implementation Proposal: <title>

## Problem Statement
What we're solving, why it matters, and what success looks like.

## Codebase Context
Brief summary of relevant existing code, architecture, and constraints.
Reference 01-codebase-analysis.md for full details.

## Option A: <Name>

### Description
What this option entails — architecture, approach, key decisions.

### Pros
- ...

### Cons
- ...

### Effort Estimate
Rough scope: S/M/L, key work items.

### Risk Assessment
What could go wrong, mitigation strategies.

---

## Option B: <Name>

### Description
...

### Pros
- ...

### Cons
- ...

### Effort Estimate
...

### Risk Assessment
...

---

## Option C: <Name>

### Description
...

### Pros
- ...

### Cons
- ...

### Effort Estimate
...

### Risk Assessment
...

---

## Recommendation

**Recommended: Option [X]**

Why this option is the best fit given the stated constraints, goals, and codebase reality.
Address why the other options were not recommended.

## Next Steps
Concrete actions to take if the recommendation is accepted.
```

The synthesis agent MUST:
- Ground each option in the actual codebase findings (not generic architecture)
- Make options meaningfully different (not just "do less" / "do more" / "do most")
- Be opinionated in the recommendation — take a clear stance
- Include effort estimates relative to the team and codebase context

## Phase 6: Quality Pass & Delivery

Read the proposal and spot-check the supporting reports. Verify:
- All three options are distinct and well-reasoned
- Pros/cons are balanced and honest (not stacking the deck for the recommendation)
- Recommendation clearly explains the reasoning
- File paths and code references are accurate
- Citations have working URLs

Report the final inventory to the user:
- File list with descriptions
- Summary of the three options (one line each)
- The recommendation
- Offer to dive deeper into any option or adjust the analysis

</process>
