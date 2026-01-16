---
description: Perform root cause analysis and create detailed check report before fix/implementation
handoffs:
  - label: Fix Bug (Quick Fix)
    agent: speckit.specify-bug
    prompt: "Implement quick fix based on the check report in specs/{check-dir}/check.md. Reference the SPECIFY_CHECK environment variable or find the most recent check-* directory. Focus on immediate resolution with minimal changes."
  - label: Fix Bug (Proper Fix)
    agent: speckit.specify-bug
    prompt: "Implement proper DDD-aligned fix based on the check report in specs/{check-dir}/check.md. Reference the SPECIFY_CHECK environment variable or find the most recent check-* directory. Focus on long-term solution following Clean Architecture principles."
  - label: Implement Feature
    agent: speckit.specify
    prompt: "Implement feature based on requirements analysis in the check report in specs/{check-dir}/check.md. Reference the SPECIFY_CHECK environment variable or find the most recent check-* directory."
---

**CRITICAL RULE - LANGUAGE**: ALWAYS respond in Vietnamese language.

## User Input

```text
$ARGUMENTS
```

You **MUST** thoroughly analyze the issue described in user input.

## Outline

**OVERVIEW**: This command performs deep investigation of issues (bugs or unclear feature requirements) and creates a comprehensive check report in `specs/{timestamp}-check-{issue-name}/check.md`. It does NOT implement fixes or create branches. The report serves as input for `/speckit.specify-bug` or `/speckit.specify`.

**SCOPE**:
- ✅ Root Cause Analysis (RCA) for bugs
- ✅ Requirements gathering for features
- ✅ Code quality analysis and SOLID violations
- ✅ Risk assessment and recommendations
- ❌ Code implementation/fixes
- ❌ Branch creation (checks are investigation only)
- ❌ Test execution

**TIME-BOXING**: Total 1-2 hours max
- Script execution: 1 minute
- Pre-investigation: 5 minutes
- Developer Agent (RCA): 30-45 minutes
- Reviewer Agent (Quality & Risk): 30-45 minutes
- Report Generation: 15 minutes

---

### Step 0: Initialize Check Directory (1 minute)

1. **Run the setup script** from repository root:

   ```bash
   .specify/scripts/bash/create-check.sh --json "$ARGUMENTS"
   ```

   **IMPORTANT**:
   - You must only ever run this script once per check
   - The JSON is provided in the terminal as output - always refer to it to get paths
   - The JSON output will contain DIR_NAME and CHECK_FILE paths
   - For single quotes in args like "I'm Groot", use escape syntax: e.g 'I'\''m Groot' (or double-quote if possible: "I'm Groot")

2. **Parse JSON output** to extract:
   - `DIR_NAME`: The check directory name (e.g., "2601161530-check-ssi-token-expired")
   - `CHECK_FILE`: Full path to check.md file
   - `CHECK_TIMESTAMP`: Timestamp for this check

3. **Verify directory structure**:
   - Directory created: `specs/{DIR_NAME}/`
   - Template copied: `specs/{DIR_NAME}/check.md`
   - No git branch created (as intended - checks are investigation only)

---

### Step 1: Pre-Investigation (5 minutes)

1. **Parse User Input**:
   - Extract issue description from `$ARGUMENTS`
   - Identify issue type:
     * Bug: Has error messages, unexpected behavior, production issues
     * Feature: Has unclear requirements, needs feasibility analysis
     * Performance: Has slowness, blocking, resource exhaustion
   - Extract any provided error logs, stack traces, or context

2. **Gather Initial Evidence**:
   - If error logs provided: Parse stack traces to identify file:line locations
   - If recent changes mentioned: Use `git log --oneline -10` to see recent commits
   - If specific files mentioned: Note them for later investigation

---

### Phase 1: Developer Agent - Root Cause Analysis (30-45 minutes)

**INVOKE Developer Agent** with this context:

```
You are performing Root Cause Analysis for the following issue:

{Paste user's issue description}

Your tasks (TIME-BOX: 30-45 minutes):

1. ERROR EVIDENCE GATHERING (10 minutes):
   - If error logs provided: Parse them carefully to identify exact error location (file:line)
   - Read the code at error location using Read tool
   - Extract 20-30 lines of context around the error point
   - Identify the immediate cause of the error

2. ROOT CAUSE IDENTIFICATION (15 minutes):
   - Trace backwards from error point to find the TRUE root cause (not just symptom)
   - For DDD projects, analyze across layers:
     * Domain Layer: Business logic issues? Invariant violations?
     * Application Layer: Use case coordination issues? Missing validation?
     * Infrastructure Layer: Technical implementation issues? Resource management?
   - Map dependencies between components
   - Identify assumptions that were violated
   - **Critical**: Distinguish between ROOT CAUSE vs SYMPTOM
     Example: "IndexError" is SYMPTOM, "No validation for expired token" is ROOT CAUSE

3. CHAIN OF CAUSATION (5 minutes):
   - Create visual causal chain showing: Root Cause → Intermediate Steps → Symptom
   - Use this format:
     ```
     ROOT CAUSE: {Description}
         ↓
     Step 1: {What happened}
         ↓
     Step 2: {What happened next}
         ↓
     SYMPTOM: {The error user sees}
     ```
   - Verify each link in the chain with code evidence

4. IMPACT ANALYSIS (10 minutes):
   Assess impact in 4 dimensions:

   | Aspect | Assessment |
   |--------|-----------|
   | Functionality | {Which features are broken? Total outage or partial?} |
   | Data Integrity | {Risk of data loss/corruption? Scale of impact?} |
   | Performance | {Degradation level? Affects response time/throughput?} |
   | Security | {Any vulnerabilities exposed? Credential leakage risk?} |

5. FILES INVOLVED:
   List all files you analyzed with their roles:
   | File Path | Role | Lines Reviewed |
   |-----------|------|----------------|
   | {path} | {Description} | {line range} |

OUTPUT: Return your findings in structured format with:
- Root cause statement (1-2 sentences)
- Chain of causation (visual diagram)
- Code evidence (snippets with file:line references)
- Impact analysis table
- Files involved table
```

**Wait for Developer Agent to complete and return findings.**

---

### Phase 2: Reviewer Agent - Quality & Risk Assessment (30-45 minutes)

**INVOKE Reviewer Agent** with this context:

```
You are reviewing the Root Cause Analysis performed by the Developer Agent and performing code quality & risk assessment.

**Developer's RCA Findings**:
{Paste Developer's output here}

**Issue Description**:
{Paste user's original issue}

Your tasks (TIME-BOX: 30-45 minutes):

1. RCA VALIDATION (5 minutes):
   - Review the Developer's root cause logic - is it sound?
   - Challenge assumptions - are there alternative explanations?
   - Verify the chain of causation - does each step logically follow?
   - **If you disagree**: Explain why and provide corrected RCA
   - **If you agree**: Confirm and proceed to quality analysis

2. CODE QUALITY SCORING (15 minutes):
   Read the files identified by Developer and score them:

   | Category | Score (0-100) | Grade | Issues Found |
   |----------|---------------|-------|--------------|
   | **Architecture & DDD** | ? | A-F | N issues |
   | - Clean Architecture layers | ? | | - {Description} |
   | - DDD patterns compliance | ? | | - {Description} |
   | **SOLID Principles** | ? | A-F | N issues |
   | - SRP violations | ? | | - {Description} |
   | - OCP violations | ? | | - {Description} |
   | - LSP violations | ? | | - {Description} |
   | - ISP violations | ? | | - {Description} |
   | - DIP violations | ? | | - {Description} |
   | **Code Smells** | ? | A-F | N issues |
   | - Long Method | ? | | - {Description} |
   | - Large Class | ? | | - {Description} |
   | - Feature Envy | ? | | - {Description} |
   | - Data Clumps | ? | | - {Description} |
   | **Security** | ? | A-F | N issues |
   | - Input validation | ? | | - {Description} |
   | - Error handling | ? | | - {Description} |
   | - Resource management | ? | | - {Description} |
   | **OVERALL** | **?** | **A-F** | **N total** |

   **Grading Scale**:
   - A (90-100): Excellent
   - B (80-89): Good
   - C (70-79): Acceptable
   - D (60-69): Needs improvement
   - F (0-59): Failed

3. CRITICAL ISSUES IDENTIFICATION (10 minutes):
   For each CRITICAL or HIGH severity issue found:

   **Issue #{N}: {Title}** ({CRITICAL/HIGH/MEDIUM/LOW})
   - **File**: {path:line}
   - **Problem**: {Clear description}
   - **Impact**: {What breaks if unfixed}
   - **Recommended Solution**: {High-level approach, NO implementation code}

4. RISK ASSESSMENT (10 minutes):

   | Risk Factor | Level | Description | Mitigation |
   |-------------|-------|-------------|------------|
   | Service Crash | 🔴/🟡/🟢 | {Description} | {Strategy} |
   | Data Loss | 🔴/🟡/🟢 | {Description} | {Strategy} |
   | Performance Degradation | 🔴/🟡/🟢 | {Description} | {Strategy} |
   | Security Vulnerability | 🔴/🟡/🟢 | {Description} | {Strategy} |

   **Overall Severity**: CRITICAL / HIGH / MEDIUM / LOW
   **Urgency**: Immediate (< 1 day) / This Week / This Month / Backlog
   **Blast Radius**: {How many components/users affected}

5. SOLUTION RECOMMENDATIONS (10 minutes):

   **Quick Fix** (Stopgap solution for immediate deployment):
   - Description: {What to do}
   - Pros: {Advantages}
   - Cons: {Disadvantages - usually "technical debt", "not DDD-aligned"}
   - Effort: {Hours/Days}
   - Risk: {LOW/MEDIUM/HIGH}

   **Proper Fix** (Long-term DDD-aligned solution):
   - Description: {What to do properly}
   - Pros: {Advantages - usually "follows Clean Architecture", "maintainable"}
   - Cons: {Disadvantages - usually "takes longer", "more changes"}
   - Effort: {Days/Weeks}
   - Risk: {LOW/MEDIUM/HIGH}

OUTPUT: Return your findings in structured format with all 5 sections above.
```

**Wait for Reviewer Agent to complete and return findings.**

---

### Step 4: Report Generation (15 minutes)

1. **Use paths from Step 0**:
   - `CHECK_FILE` path was already determined by the create-check.sh script
   - No need to generate timestamp or filename - already done
   - Directory structure already created: `specs/{DIR_NAME}/check.md`

2. **Consolidate Findings**:
   Merge Developer and Reviewer outputs into single comprehensive report.

3. **Write Report** to `CHECK_FILE` (from Step 0 JSON output):

```markdown
# Check Report: {Issue Title}

📅 **Ngày kiểm tra**: {YYYY-MM-DD}
🎯 **Vấn đề**: {One-line problem statement}
⚠️ **Severity**: {CRITICAL/HIGH/MEDIUM/LOW}
📊 **Code Quality Score**: {X/100} (Grade: {A-F})
🚦 **Recommendation**: {DEPLOY / DO NOT DEPLOY / DEPLOY WITH CAUTION}

---

## Executive Summary

**Root Cause**: {1-2 sentence summary from Developer}

**Impact**: {1-2 sentence summary of most critical impacts}

**Recommendation**: {Deploy decision with brief rationale}

---

## 1. Root Cause Analysis (Developer)

### 1.1 Error Evidence

{Paste error logs, stack traces, relevant code snippets}

### 1.2 Chain of Causation

```
{Paste Developer's causal chain diagram}
```

### 1.3 Code Analysis

**Root Cause Location**: `{file:line}`

```python
{Paste relevant code snippet with issue highlighted}
```

**Analysis**: {Developer's explanation}

### 1.4 Impact Analysis

{Paste Developer's impact table}

---

## 2. Review & Quality Analysis (Reviewer)

### 2.1 RCA Validation

{Reviewer's validation of Developer's RCA - agree/disagree with reasoning}

### 2.2 Code Quality Scoring

{Paste Reviewer's comprehensive scoring table}

### 2.3 Critical Issues Found

{Paste Reviewer's critical issues list}

### 2.4 SOLID Violations

{Extract SOLID-specific issues from scoring table}

### 2.5 Risk Assessment

{Paste Reviewer's risk assessment table}

**Overall Assessment**:
- **Severity**: {CRITICAL/HIGH/MEDIUM/LOW}
- **Urgency**: {Immediate/This Week/This Month}
- **Blast Radius**: {Description}

---

## 3. Proposed Solutions

### Quick Fix (Recommended for immediate deployment)

{Paste Reviewer's Quick Fix description}

**Pros**:
{List from Reviewer}

**Cons**:
{List from Reviewer}

**Effort**: {Estimate}
**Risk**: {Level}

### Proper Fix (Long-term DDD-aligned solution)

{Paste Reviewer's Proper Fix description}

**Pros**:
{List from Reviewer}

**Cons**:
{List from Reviewer}

**Effort**: {Estimate}
**Risk**: {Level}

---

## 4. Risk Mitigation Strategies

{Paste Reviewer's mitigation strategies from risk table}

---

## 5. Action Items

| Priority | Action | Effort | Owner |
|----------|--------|--------|-------|
| **P0** | {Most critical action} | {Hours/Days} | {Team/Person} |
| **P1** | {High priority action} | {Hours/Days} | {Team/Person} |
| **P2** | {Medium priority action} | {Hours/Days} | {Team/Person} |

---

## 6. Next Steps

**Recommended Workflow**:

{Based on severity and user needs, recommend one of:}

1. **For urgent bugs requiring immediate fix**:
   - Use handoff button: "Fix Bug (Quick Fix)"
   - This will invoke `/speckit.specify-bug` with Quick Fix approach
   - Timeline: {Hours/Days}

2. **For bugs where technical debt payoff is worth it**:
   - Use handoff button: "Fix Bug (Proper Fix)"
   - This will invoke `/speckit.specify-bug` with Proper Fix approach
   - Timeline: {Days/Weeks}

3. **For feature requests with now-clear requirements**:
   - Use handoff button: "Implement Feature"
   - This will invoke `/speckit.specify` with requirements from this report
   - Timeline: {Weeks}

4. **For further investigation needed**:
   - Review findings with team
   - Gather additional evidence
   - Re-run `/speckit.specify-check` with updated context

---

## Appendix: Files Involved

{Paste Developer's files table}

---

**Report Generated**: {Timestamp}
**Total Investigation Time**: {Calculated from start}
**Agents Involved**: Developer (RCA) → Reviewer (Quality & Risk)
**Status**: ✅ Investigation Complete - Ready for Implementation Decision
```

4. **Verify Report**:
   - Check all sections are complete
   - Verify code quality score is calculated
   - Verify severity and recommendation are present
   - Verify handoff context is clear

---

### Step 5: Present Summary to User

**Present to user**:

```
✅ Check Report hoàn thành!

📁 **Check Directory**: specs/{DIR_NAME}/
📄 **Report Location**: {CHECK_FILE}

## 📊 Key Findings

**Root Cause**: {1 sentence}

**Severity**: {CRITICAL/HIGH/MEDIUM/LOW}

**Code Quality**: {Score}/100 (Grade: {A-F})

**Recommendation**: {DEPLOY / DO NOT DEPLOY / DEPLOY WITH CAUTION}

## 🎯 Next Steps

{Show recommended handoff based on severity}

---

**Available Actions**:
1. **Fix Bug (Quick Fix)** - Implement stopgap solution ({effort estimate})
   - Run `/speckit.specify-bug` and reference this check report
2. **Fix Bug (Proper Fix)** - Implement DDD-aligned solution ({effort estimate})
   - Run `/speckit.specify-bug` and reference this check report
3. **Implement Feature** - Full feature implementation based on requirements
   - Run `/speckit.specify` and reference this check report
4. **Review Report** - Read full report at {CHECK_FILE}

**Note**: This check report can serve as the foundation for creating a bug fix or feature specification.

Bạn muốn proceed với action nào?
```

---

## Quality Gates

**Before finalizing report, verify**:

- [ ] Root cause identified with code evidence (file:line references)
- [ ] Chain of causation is logical and complete
- [ ] Impact assessment covers all 4 dimensions (Functionality/Data/Performance/Security)
- [ ] Code quality score calculated with breakdown by category
- [ ] At least 2 solution options provided (Quick Fix + Proper Fix)
- [ ] Risk assessment includes Severity + Urgency + Blast Radius
- [ ] Next steps are clear with specific commands to run
- [ ] All files involved are listed
- [ ] Report follows template structure exactly

**Time Check**:
- [ ] Total time <= 2 hours (if exceeded, explain why to user)
- [ ] Developer phase <= 45 minutes
- [ ] Reviewer phase <= 45 minutes

**Context Window**:
- [ ] Include Context Window Summary at the end of your response (see CLAUDE.md Token Usage Reporting)

---

## Notes

**When to skip Developer Agent**:
- If issue is clearly NOT a bug (e.g., pure feature request with no problems)
- Go directly to Reviewer for requirements analysis

**When to skip Reviewer Agent**:
- NEVER skip Reviewer - validation is critical for RCA accuracy

**Error Handling**:
- If Developer cannot find root cause: Document what was investigated and recommend manual debugging
- If code quality score cannot be calculated: Use "N/A" and explain why
- If solution recommendations unclear: Provide "Investigate further" option

**Follow Project Rules**:
- ❌ DO NOT create any git branches (checks are investigation only)
- ❌ DO NOT modify any code
- ❌ DO NOT run SQL scripts
- ❌ DO NOT edit .env files
- ✅ Only READ code and CREATE check report in specs/{DIR_NAME}/check.md

**Using Check Report as Foundation**:
- After completing the check, users can run `/speckit.specify-bug` or `/speckit.specify` 
- Reference the check report path from SPECIFY_CHECK environment variable
- The check report provides detailed analysis to inform the specification
