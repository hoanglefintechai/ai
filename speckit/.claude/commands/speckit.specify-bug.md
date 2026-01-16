---
description: Create bug specification with root cause analysis from a bug description.
handoffs:
  - label: Build Bug Fix Plan
    agent: speckit.plan
    prompt: Create a plan for fixing this bug. I am building with...
  - label: Clarify Bug Details
    agent: speckit.clarify
    prompt: Clarify bug specification requirements
    send: true
---

**CRITICAL RULE - LANGUAGE**: ALWAYS respond in Vietnamese language.

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Outline

The text the user typed after `/speckit.specify-bug` in the triggering message **is** the bug description. Assume you always have it available in this conversation even if `$ARGUMENTS` appears literally below. Do not ask the user to repeat it unless they provided an empty command.

Given that bug description, do this:

1. **Generate a concise short name** (2-4 words) for the branch:
   - Analyze the bug description and extract the most meaningful keywords
   - Create a 2-4 word short name that captures the essence of the bug
   - Use fix-noun format when possible (e.g., "fix-twap-volume", "fix-payment-timeout")
   - Preserve technical terms and acronyms (TWAP, VWAP, API, etc.)
   - Keep it concise but descriptive enough to understand the bug at a glance
   - The short name will automatically be prefixed with "fix-" if not already present
   - Examples:
     - "TWAP orders not handling volume correctly" → "fix-twap-volume"
     - "Payment processing timeout issue" → "fix-payment-timeout"
     - "OAuth2 authentication fails intermittently" → "fix-oauth2-auth"
     - "User profile data not saving" → "fix-profile-save"

2. **Check for existing branches before creating new one**:

   a. First, fetch all remote branches to ensure we have the latest information:

      ```bash
      git fetch --all --prune
      ```

   b. Find the highest bug fix number across all sources:
      - Remote branches: `git ls-remote --heads origin | grep -E 'refs/heads/[0-9]+-fix-'`
      - Local branches: `git branch | grep -E '^[* ]*[0-9]+-fix-'`
      - Bug specs directories: Check for directories matching `specs/[0-9]+-fix-*`

   c. Determine the next available number:
      - Extract all numbers from all three sources
      - Find the highest number N
      - Use N+1 for the new branch number

   d. Run the script `.specify/scripts/bash/create-bug-fix.sh --json "$ARGUMENTS"` with the calculated number and short-name:
      - Pass `--number N+1` and `--short-name "your-short-name"` along with the bug description
      - Optionally pass `--severity <level>` (Critical/High/Medium/Low) and `--priority <level>` (P1/P2/P3/P4)
      - If severity not specified, the script will auto-detect from keywords in the description
      - Bash example: `.specify/scripts/bash/create-bug-fix.sh --json "$ARGUMENTS" --number 5 --short-name "fix-twap-volume" --severity High "TWAP orders not handling volume correctly"`
      - The script will automatically prefix the short-name with "fix-" if not present

   **IMPORTANT**:
   - Check all three sources (remote branches, local branches, bug specs directories) to find the highest number
   - Only match branches/directories with the "fix-" pattern
   - If no existing bug fix branches/directories found, start with number 1
   - You must only ever run this script once per bug
   - The JSON is provided in the terminal as output - always refer to it to get the actual content you're looking for
   - The JSON output will contain BRANCH_NAME, SPEC_FILE paths, SEVERITY, and PRIORITY
   - For single quotes in args like "I'm fixing", use escape syntax: e.g 'I'\''m fixing' (or double-quote if possible: "I'm fixing")

3. Load `.specify/templates/spec-template-bug.md` to understand required sections.

4. Follow this execution flow:

    1. Parse bug description from Input
       If empty: ERROR "No bug description provided"
    2. Extract key information from description:
       - What is broken?
       - Expected vs actual behavior
       - Symptoms and error messages
       - Affected components
    3. For unclear aspects:
       - Make informed guesses based on context and industry standards
       - Only mark with [NEEDS INVESTIGATION: specific question] if:
         - Critical information is missing for root cause analysis
         - Multiple possible root causes with different fix approaches
         - No reasonable hypothesis exists
       - **LIMIT: Maximum 3 [NEEDS INVESTIGATION] markers total**
       - Prioritize investigations by impact: root cause > fix strategy > testing approach
    4. Fill Bug Symptoms & Evidence section
       - Include reproduction steps (even if hypothetical based on description)
       - List evidence mentioned in description
       If no clear symptoms: ERROR "Cannot determine bug symptoms"
    5. Conduct Root Cause Analysis
       - Use 5 Whys methodology
       - Identify affected components and code locations
       - Make educated guesses based on similar issues
       - Mark unclear root causes with [NEEDS INVESTIGATION] if no reasonable hypothesis
    6. Assess Impact
       - Fill severity classification matrix
       - Justify severity level based on dimensions
       - Use severity from script output (auto-detected or provided)
    7. Propose Fix Strategies
       - Provide at least 2 alternative approaches
       - Compare tradeoffs objectively
       - Recommend best option with justification
    8. Define Testing Requirements
       - Create test scenarios to verify fix
       - Include regression tests
       - Aim for ≥80% coverage of affected paths
    9. Return: SUCCESS (bug spec ready for planning)

5. Write the bug specification to SPEC_FILE using the template structure, replacing placeholders with concrete details derived from the bug description (arguments) while preserving section order and headings.

6. **Bug Specification Quality Validation**: After writing the initial spec, validate it against quality criteria:

   a. **Create Bug Spec Quality Checklist**: The template already includes a validation checklist at the end. Review it against these quality gates:

      **Quality Gates** (all must pass):
      - **GATE 1: Bug Reproducibility** - Can reproduce bug 100% of the time OR have clear hypothesis why it's intermittent
      - **GATE 2: Root Cause Validation** - Root cause is identified with evidence OR marked [NEEDS INVESTIGATION] with specific hypothesis
      - **GATE 3: Impact Quantification** - All impact dimensions filled with data/estimates
      - **GATE 4: Fix Strategy Completeness** - At least 2 fix options with tradeoff analysis
      - **GATE 5: Testing Strategy** - Test scenarios cover ≥80% of affected code paths
      - **GATE 6: Knowledge Capture** - Lessons learned and prevention measures documented

   b. **Run Validation Check**: Review the bug spec against each quality gate:
      - For each gate, determine if it passes or fails
      - Document specific issues found (quote relevant spec sections)

   c. **Handle Validation Results**:

      - **If all gates pass**: Proceed to step 7

      - **If gates fail (excluding [NEEDS INVESTIGATION])**:
        1. List the failing gates and specific issues
        2. Update the spec to address each issue
        3. Re-run validation until all gates pass (max 3 iterations)
        4. If still failing after 3 iterations, document remaining issues in notes and warn user

      - **If [NEEDS INVESTIGATION] markers remain**:
        1. Extract all [NEEDS INVESTIGATION: ...] markers from the spec
        2. **LIMIT CHECK**: If more than 3 markers exist, keep only the 3 most critical (by impact on root cause/fix strategy) and make educated guesses for the rest
        3. For each investigation needed (max 3), present questions to user in this format:

           ```markdown
           ## Investigation [N]: [Topic]

           **Context**: [Quote relevant spec section]

           **What we need to investigate**: [Specific question from NEEDS INVESTIGATION marker]

           **Hypotheses**:

           | Option | Hypothesis | Implications for Fix |
           |--------|------------|---------------------|
           | A      | [First hypothesis] | [What this means for the fix approach] |
           | B      | [Second hypothesis] | [What this means for the fix approach] |
           | C      | [Third hypothesis] | [What this means for the fix approach] |
           | Custom | Provide your own hypothesis | [Explain how to provide custom input] |

           **Your choice**: _[Wait for user response]_
           ```

        4. **CRITICAL - Table Formatting**: Ensure markdown tables are properly formatted:
           - Use consistent spacing with pipes aligned
           - Each cell should have spaces around content: `| Content |` not `|Content|`
           - Header separator must have at least 3 dashes: `|--------|`
           - Test that the table renders correctly in markdown preview
        5. Number investigations sequentially (I1, I2, I3 - max 3 total)
        6. Present all investigations together before waiting for responses
        7. Wait for user to respond with their choices for all investigations (e.g., "I1: A, I2: Custom - [details], I3: B")
        8. Update the spec by replacing each [NEEDS INVESTIGATION] marker with the user's selected or provided hypothesis
        9. Re-run validation after all investigations are resolved

   d. **Update Validation Status**: Mark the validation checklist at the end of the bug spec with current pass/fail status

7. Report completion with branch name, bug spec file path, severity/priority, validation results, and readiness for the next phase (`/speckit.clarify` or `/speckit.plan`).

8. **MANDATORY: Include Context Window Summary** at the end of your response using the format specified in CLAUDE.md Token Usage Reporting section.

**NOTE:** The script creates and checks out the new bug fix branch and initializes the bug spec file before writing.

## General Guidelines

## Quick Guidelines

- Focus on **WHAT is broken** and **WHY it's broken** (root cause).
- Avoid HOW to implement the fix (no code details, just strategy).
- Written for technical audience but focus on analysis, not implementation.
- Include concrete evidence and data whenever possible.
- Use 5 Whys methodology for root cause analysis.
- Propose multiple fix alternatives with tradeoffs.

### Section Requirements

- **Mandatory sections**: Bug Summary, Symptoms & Evidence, Root Cause Analysis, Impact Assessment, Fix Strategy, Testing Requirements, Regression Prevention, Knowledge Base
- **Optional sections**: Dependencies & Constraints, Fix Implementation Tracking
- When a section doesn't apply, remove it entirely (don't leave as "N/A")

### For AI Generation

When creating this bug spec from a user prompt:

1. **Make informed hypotheses**: Use context, error patterns, and system knowledge to form root cause hypotheses
2. **Document assumptions**: Record reasonable assumptions in Root Cause Analysis section
3. **Limit investigations**: Maximum 3 [NEEDS INVESTIGATION] markers - use only for:
   - Root cause is genuinely unclear with no reasonable hypothesis
   - Multiple contradictory root causes possible
   - Critical information missing that blocks fix strategy
4. **Prioritize investigations**: root cause > fix strategy > testing approach > process improvements
5. **Think like a debugger**: Follow evidence trail, use 5 Whys, identify contributing factors
6. **Common areas needing investigation** (only if no reasonable hypothesis exists):
   - Root cause when multiple components could be involved
   - Intermittent bugs with unclear trigger conditions
   - Race conditions or timing-dependent issues
   - Security vulnerabilities with unclear attack vectors

**Examples of reasonable hypotheses** (don't mark as NEEDS INVESTIGATION):

- Logic errors: Likely causes based on code patterns
- Validation issues: Missing checks or incorrect validation rules
- State management: Incorrect state transitions or data synchronization
- Integration issues: API contract mismatches or data format problems
- Performance issues: Inefficient algorithms or resource bottlenecks

### Severity Auto-Detection

The script automatically detects severity from keywords in the bug description:

- **Critical**: crash, data loss, security, breach, exploit, down, outage, cannot, impossible
- **High**: urgent, blocker, blocking, major, severe, failure, broken, fail
- **Low**: typo, cosmetic, minor, trivial, nice to have, polish
- **Medium**: Default if no severity keywords detected

Priority is auto-assigned based on severity if not provided:
- Critical/High → P1
- Medium → P2
- Low → P3

### Root Cause Analysis Guidelines

Use the 5 Whys methodology:

1. **Why 1**: Why did the bug occur? (Immediate cause)
2. **Why 2**: Why did that condition exist? (Contributing factor)
3. **Why 3**: Why was that allowed? (System design issue)
4. **Why 4**: Why wasn't this caught? (Process gap)
5. **Why 5**: Why did the process allow this? (Root cause)

Not all bugs require 5 levels - stop when you reach the actionable root cause.

### Fix Strategy Guidelines

Provide at least 2 alternatives:

1. **Quick Fix**: Minimal changes, addresses symptoms, may not prevent recurrence
2. **Proper Fix**: Addresses root cause, more comprehensive, higher effort
3. **Architectural Fix** (optional): Prevents similar bugs, significant refactoring

Compare tradeoffs:
- Effort (time/complexity)
- Risk (regression potential)
- Maintainability (long-term code health)
- Completeness (does it address root cause)

### Testing Requirements Guidelines

Test scenarios must cover:

1. **Primary Fix Validation**: Verify the bug is fixed
2. **Edge Cases**: Test boundary conditions
3. **Regression Tests**: Ensure existing functionality still works
4. **Related Scenarios**: Test similar code paths that might have same issue

Aim for ≥80% coverage of affected code paths.

### Integration with Workflows

This command integrates with existing bug-fixing workflows:

- **After `/speckit.specify-bug`**: Use `/speckit.plan` to create technical implementation plan
- **For complex bugs**: Use `/speckit.clarify` if many [NEEDS INVESTIGATION] markers exist
- **Fast path**: If bug spec is complete and clear, proceed directly to `/speckit.tasks`

Comparison with keyword workflows:
- **`do fix`**: Full workflow including RCA - equivalent to `/speckit.specify-bug` → `/speckit.plan` → implement → review
- **`fast fix`**: Quick fix without formal spec - skip `/speckit.specify-bug` for trivial bugs
- **`do check`**: Triage only - similar to `/speckit.specify-bug` but stops after RCA

Use `/speckit.specify-bug` when:
- Bug is complex and needs thorough RCA
- Multiple team members will work on fix
- Documentation is important for knowledge transfer
- Bug fix requires review and approval
- Similar bugs might occur and need prevention strategy
