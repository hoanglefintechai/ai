# Check Report: [Issue Title]

📅 **Ngày kiểm tra**: [YYYY-MM-DD]  
🎯 **Vấn đề**: [One-line problem statement]  
⚠️ **Severity**: [CRITICAL/HIGH/MEDIUM/LOW]  
📊 **Code Quality Score**: [X/100] (Grade: [A-F])  
🚦 **Recommendation**: [DEPLOY / DO NOT DEPLOY / DEPLOY WITH CAUTION]

---

## Executive Summary

**Root Cause**: [1-2 sentence summary of root cause]

**Impact**: [1-2 sentence summary of most critical impacts]

**Recommendation**: [Deploy decision with brief rationale]

---

## 1. Root Cause Analysis

### 1.1 Error Evidence

[Paste error logs, stack traces, relevant code snippets]

### 1.2 Chain of Causation

```
ROOT CAUSE: [Description]
    ↓
Step 1: [What happened]
    ↓
Step 2: [What happened next]
    ↓
SYMPTOM: [The error user sees]
```

### 1.3 Code Analysis

**Root Cause Location**: `[file:line]`

```python
# Paste relevant code snippet with issue highlighted
```

**Analysis**: [Detailed explanation]

### 1.4 Impact Analysis

| Aspect | Assessment |
|--------|-----------|
| Functionality | [Which features are broken? Total outage or partial?] |
| Data Integrity | [Risk of data loss/corruption? Scale of impact?] |
| Performance | [Degradation level? Affects response time/throughput?] |
| Security | [Any vulnerabilities exposed? Credential leakage risk?] |

---

## 2. Code Quality Assessment

### 2.1 Quality Scoring

| Category | Score (0-100) | Grade | Issues Found |
|----------|---------------|-------|--------------|
| **Architecture & DDD** | [?] | [A-F] | [N issues] |
| - Clean Architecture layers | [?] | | - [Description] |
| - DDD patterns compliance | [?] | | - [Description] |
| **SOLID Principles** | [?] | [A-F] | [N issues] |
| - SRP violations | [?] | | - [Description] |
| - OCP violations | [?] | | - [Description] |
| - LSP violations | [?] | | - [Description] |
| - ISP violations | [?] | | - [Description] |
| - DIP violations | [?] | | - [Description] |
| **Code Smells** | [?] | [A-F] | [N issues] |
| - Long Method | [?] | | - [Description] |
| - Large Class | [?] | | - [Description] |
| - Feature Envy | [?] | | - [Description] |
| - Data Clumps | [?] | | - [Description] |
| **Security** | [?] | [A-F] | [N issues] |
| - Input validation | [?] | | - [Description] |
| - Error handling | [?] | | - [Description] |
| - Resource management | [?] | | - [Description] |
| **OVERALL** | **[?]** | **[A-F]** | **[N total]** |

**Grading Scale**:
- A (90-100): Excellent
- B (80-89): Good
- C (70-79): Acceptable
- D (60-69): Needs improvement
- F (0-59): Failed

### 2.2 Critical Issues

**Issue #1: [Title]** ([CRITICAL/HIGH/MEDIUM/LOW])
- **File**: [path:line]
- **Problem**: [Clear description]
- **Impact**: [What breaks if unfixed]
- **Recommended Solution**: [High-level approach, NO implementation code]

### 2.3 Risk Assessment

| Risk Factor | Level | Description | Mitigation |
|-------------|-------|-------------|------------|
| Service Crash | 🔴/🟡/🟢 | [Description] | [Strategy] |
| Data Loss | 🔴/🟡/🟢 | [Description] | [Strategy] |
| Performance Degradation | 🔴/🟡/🟢 | [Description] | [Strategy] |
| Security Vulnerability | 🔴/🟡/🟢 | [Description] | [Strategy] |

**Overall Assessment**:
- **Severity**: [CRITICAL/HIGH/MEDIUM/LOW]
- **Urgency**: [Immediate (< 1 day) / This Week / This Month / Backlog]
- **Blast Radius**: [How many components/users affected]

---

## 3. Proposed Solutions

### Quick Fix (Stopgap solution for immediate deployment)

**Description**: [What to do]

**Pros**:
- [Advantage 1]
- [Advantage 2]

**Cons**:
- [Disadvantage 1 - usually "technical debt", "not DDD-aligned"]
- [Disadvantage 2]

**Effort**: [Hours/Days]  
**Risk**: [LOW/MEDIUM/HIGH]

### Proper Fix (Long-term DDD-aligned solution)

**Description**: [What to do properly]

**Pros**:
- [Advantage 1 - usually "follows Clean Architecture", "maintainable"]
- [Advantage 2]

**Cons**:
- [Disadvantage 1 - usually "takes longer", "more changes"]
- [Disadvantage 2]

**Effort**: [Days/Weeks]  
**Risk**: [LOW/MEDIUM/HIGH]

---

## 4. Risk Mitigation Strategies

[List mitigation strategies from risk assessment table]

1. **[Risk Factor]**: [Mitigation strategy]
2. **[Risk Factor]**: [Mitigation strategy]

---

## 5. Action Items

| Priority | Action | Effort | Owner |
|----------|--------|--------|-------|
| **P0** | [Most critical action] | [Hours/Days] | [Team/Person] |
| **P1** | [High priority action] | [Hours/Days] | [Team/Person] |
| **P2** | [Medium priority action] | [Hours/Days] | [Team/Person] |

---

## 6. Next Steps

**Recommended Workflow**:

[Based on severity, recommend one of these:]

1. **For urgent bugs requiring immediate fix**:
   - Run: `/speckit.specify-bug` with Quick Fix approach
   - Reference this check report in bug spec
   - Timeline: [Hours/Days]

2. **For bugs where technical debt payoff is worth it**:
   - Run: `/speckit.specify-bug` with Proper Fix approach
   - Reference this check report in bug spec
   - Timeline: [Days/Weeks]

3. **For feature requests with now-clear requirements**:
   - Run: `/speckit.specify` with requirements from this report
   - Timeline: [Weeks]

4. **For further investigation needed**:
   - Review findings with team
   - Gather additional evidence
   - Re-run `/speckit.specify-check` with updated context

---

## Appendix: Files Involved

| File Path | Role | Lines Reviewed |
|-----------|------|----------------|
| [path] | [Description] | [line range] |

---

**Report Generated**: [Timestamp]  
**Total Investigation Time**: [Duration]  
**Agents Involved**: Developer (RCA) → Reviewer (Quality & Risk)  
**Status**: ✅ Investigation Complete - Ready for Implementation Decision
