---
name: research
description: Deep multi-agent research on any topic — scopes the question, spawns parallel research waves, synthesizes into a structured report
argument-hint: "[topic]"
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
Run a structured, multi-wave research project on any topic. Produces a folder of well-organized markdown documents with citations, an executive summary, and a sources bibliography.

**What it does:**
1. Scopes the research through interactive questions (goal, audience, depth, in/out of scope)
2. Designs document structure and agent assignments
3. Spawns Wave 1: parallel deep-research agents (one per topic area)
4. Spawns Wave 2: synthesis agents (executive summary, cross-cutting playbook, sources consolidation)
5. Wave 3: quality pass for consistency and cross-references
</objective>

<context>
User-provided topic (if any): $ARGUMENTS
</context>

<process>

## Phase 1: Scoping

If $ARGUMENTS is empty or very short, ask the user what they want to research.

Then ask the user these scoping questions using AskUserQuestion (batch up to 4 at a time):

**Round 1:**
1. **Research goal** — "What is the primary goal of this research?" Options: "Landscape overview", "Decision support" (comparing options), "Threat/risk analysis", "Technical deep-dive"
2. **Audience** — "Who is the audience for this report?" Options: "Just me (working notes)", "Technical team", "Leadership/exec", "External/public"
3. **Depth** — "How deep should the research go?" Options: "Quick scan (3-5 pages)", "Standard report (10-20 pages)", "Comprehensive (20-50+ pages)"
4. **Output location** — "Where should the report be saved?" Suggest a default based on the topic: `research/<topic-slug>/` relative to the current working directory. Let the user override.

**Round 2:**
5. **Scope boundaries** — Ask the user: "What specific subtopics or areas MUST be covered?" (free text)
6. **Exclusions** — Ask the user: "Anything explicitly OUT OF SCOPE or that you want excluded?" (free text)

## Phase 2: Plan the Research

Based on scoping answers, design:

1. **Document structure** — Decide how many output files, what each covers. Follow this template:
   ```
   <output-dir>/
     00-executive-summary.md    # Always present
     01-<topic>.md              # One per major subtopic
     02-<topic>.md
     ...
     NN-<final-topic>.md
     sources.md                 # Always present — consolidated bibliography
   ```
   For "Quick scan" depth: 1-2 topic files + summary + sources.
   For "Standard report": 3-5 topic files + summary + sources.
   For "Comprehensive": 5-8 topic files + summary + optional playbook/recommendations + sources.

2. **Agent assignments** — Map each topic file to a research agent. Each agent gets:
   - A specific focus area
   - Key search topics and questions to answer
   - Instructions on structure (H2/H3 headers, inline citations, mechanism descriptions)
   - The output file path
   - A word count target based on depth setting

3. **Present the plan** to the user for approval before proceeding. Show:
   - Planned document structure (file list with descriptions)
   - Number of agents per wave
   - Estimated scope

   If the user wants changes, revise. If approved, proceed.

## Phase 3: Wave 1 — Parallel Deep Research

Launch all topic-area research agents in parallel using the Agent tool with `run_in_background: true`.

Each agent prompt MUST include:
- Clear research scope and subtopics to cover
- Instruction to use WebSearch and WebFetch for current sources
- Instruction to include inline citations with URLs
- Instruction to use H2 headers for major topics, H3 for subtopics
- The exact output file path
- Instruction to start with HTML comment frontmatter:
  ```
  <!--
  title: <document title>
  author: Research Agent <letter>
  date: <today's date>
  -->
  ```

Wait for all Wave 1 agents to complete. Monitor progress by checking file existence periodically.

## Phase 4: Wave 2 — Synthesis

After all Wave 1 files exist, launch 2-3 synthesis agents in parallel:

**Agent: Executive Summary** (always)
- Reads all Wave 1 output files
- Produces `00-executive-summary.md` with:
  - Overview (what this covers, why it matters)
  - Key findings (8-12 bullet points)
  - Risk/comparison matrix (if applicable to the topic)
  - Top recommendations or takeaways
  - Document index linking all other files

**Agent: Sources** (always)
- Reads all Wave 1 output files
- Extracts and de-duplicates every citation
- Produces `sources.md` organized by source type (papers, articles, tools, etc.)

**Agent: Playbook/Recommendations** (only for Comprehensive depth or Threat/risk analysis goal)
- Reads all Wave 1 output files
- Produces an actionable recommendations or playbook document
- Maps recommendations back to specific findings

Wait for all Wave 2 agents to complete.

## Phase 5: Wave 3 — Quality Pass

Read the executive summary and spot-check 1-2 topic files. Verify:
- Each document has proper markdown structure with headers
- Executive summary accurately reflects the detailed findings
- Document index links are correct
- Sources file exists and is organized

Report the final inventory to the user:
- File list with sizes
- Total page count
- Any caveats (e.g., web access denied, topic areas that need supplementing)
- Offer to do a verification pass or expand any section

</process>
