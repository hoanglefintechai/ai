# Bug Specification: [BUG NAME]

**Bug Branch**: `[###-fix-bug-name]`
**Created**: [DATE]
**Status**: Draft
**Severity**: [Critical/High/Medium/Low]
**Priority**: [P1/P2/P3/P4]
**Input**: User description: "$ARGUMENTS"

## Bug Summary *(mandatory)*

<!--
  ACTION REQUIRED: Provide clear, concise summary of the bug
  - What is broken?
  - What is the expected behavior?
  - What is the actual behavior?
-->

### Description

[Describe the bug clearly and concisely]

### Expected Behavior

[Describe what should happen]

### Actual Behavior

[Describe what actually happens]

### Impact

[Describe the impact on users/system/business]

### Environment

- **System/Component**: [Which part of the system is affected]
- **Version/Branch**: [Software version or git branch]
- **Environment**: [Production/Staging/Development]
- **First Detected**: [When was this first noticed]

## Bug Symptoms & Evidence *(mandatory)*

<!--
  ACTION REQUIRED: Provide concrete evidence and reproduction steps
-->

### Reproduction Steps

1. [First step]
2. [Second step]
3. [Third step]
4. [Observe the bug]

**Reproduction Rate**: [X/X attempts] ([percentage]%)

### Test Data/Conditions

```
[Provide specific test data, configuration, or conditions needed to reproduce]
```

### Evidence

- **Logs**:
  ```
  [Paste relevant log excerpts]
  ```

- **Screenshots/Videos**: [Links or embedded images if applicable]

- **Error Messages**:
  ```
  [Paste exact error messages]
  ```

- **Stack Traces**:
  ```
  [Paste relevant stack traces]
  ```

### Observed Patterns

- **Frequency**: [Always/Intermittent/Rare]
- **Triggers**: [What actions/conditions trigger the bug]
- **Workarounds**: [Any temporary workarounds discovered]

## Root Cause Analysis *(mandatory)*

<!--
  ACTION REQUIRED: Use 5 Whys or similar methodology
  Mark unclear areas with [NEEDS INVESTIGATION: specific question]
  LIMIT: Maximum 3 [NEEDS INVESTIGATION] markers total
-->

### Investigation Process

1. **Initial Hypothesis**: [What did we initially think was the cause]

2. **Investigation Steps**:
   - [Step 1: What was checked]
   - [Step 2: What was found]
   - [Step 3: Further investigation]

3. **5 Whys Analysis**:
   - **Why 1**: Why did the bug occur? → [Answer]
   - **Why 2**: Why did that happen? → [Answer]
   - **Why 3**: Why did that condition exist? → [Answer]
   - **Why 4**: Why was that not prevented? → [Answer]
   - **Why 5**: Why did the process allow this? → [Answer]

### Root Cause

[State the confirmed root cause clearly]

**Evidence**: [What evidence confirms this root cause]

### Affected Components

- **Primary**: [Main component/module affected]
- **Secondary**: [Related components that may be impacted]
- **Code Locations**:
  - `path/to/file.py:line_number` - [Brief description]
  - `path/to/another_file.py:line_number` - [Brief description]

### Contributing Factors

- [Factor 1: e.g., missing validation]
- [Factor 2: e.g., incorrect assumption]
- [Factor 3: e.g., race condition]

## Impact Assessment *(mandatory)*

<!--
  ACTION REQUIRED: Quantify the impact using severity matrix
-->

### Severity Classification

| Dimension | Level | Justification |
|-----------|-------|---------------|
| **User Impact** | [None/Low/Medium/High/Critical] | [How many users affected, how severely] |
| **Business Impact** | [None/Low/Medium/High/Critical] | [Financial, reputation, compliance impact] |
| **Frequency** | [Rare/Occasional/Frequent/Always] | [How often does this occur] |
| **Scope** | [Isolated/Limited/Widespread/System-wide] | [How many components affected] |
| **Data Integrity** | [None/Low/Medium/High/Critical] | [Risk to data correctness/consistency] |
| **Security** | [None/Low/Medium/High/Critical] | [Security implications] |

**Overall Severity**: [Critical/High/Medium/Low] - [Justification based on above dimensions]

### Affected Users/Scenarios

- **User Segment 1**: [Description of affected users]
  - **Count**: [Estimated number or percentage]
  - **Impact**: [How they are impacted]

- **Scenario 1**: [Specific use case that fails]
  - **Frequency**: [How often this scenario occurs]
  - **Workaround Available**: [Yes/No - describe if yes]

### Risk Assessment

- **Regression Risk**: [Low/Medium/High] - [Likelihood fix will break other functionality]
- **Rollback Risk**: [Low/Medium/High] - [Difficulty of rolling back if fix fails]
- **Propagation Risk**: [Low/Medium/High] - [Risk of bug spreading to other components]

## Fix Strategy Options *(mandatory)*

<!--
  ACTION REQUIRED: Provide at least 2 alternative fix approaches
  Compare tradeoffs objectively
-->

### Option 1: [Fix Strategy Name] *(Recommended)*

**Approach**: [Describe the fix approach at a high level]

**Changes Required**:
- [Change 1 in component X]
- [Change 2 in component Y]
- [Change 3 in configuration Z]

**Pros**:
- ✅ [Advantage 1]
- ✅ [Advantage 2]

**Cons**:
- ❌ [Disadvantage 1]
- ❌ [Disadvantage 2]

**Estimated Effort**: [X hours/days]

**Risk Level**: [Low/Medium/High]

---

### Option 2: [Alternative Fix Strategy Name]

**Approach**: [Describe the alternative approach]

**Changes Required**:
- [Change 1]
- [Change 2]

**Pros**:
- ✅ [Advantage 1]
- ✅ [Advantage 2]

**Cons**:
- ❌ [Disadvantage 1]
- ❌ [Disadvantage 2]

**Estimated Effort**: [X hours/days]

**Risk Level**: [Low/Medium/High]

---

### Option 3: [Another Alternative] *(optional)*

[Same structure as above]

---

### Recommendation

**Selected Option**: Option [X] - [Strategy Name]

**Justification**: [Why this option is best - consider effort, risk, maintainability]

## Testing Requirements *(mandatory)*

<!--
  ACTION REQUIRED: Define comprehensive test scenarios
  Must include regression tests and edge cases
-->

### Test Scenarios

#### Scenario 1: [Primary Bug Fix Validation]

**Given**: [Initial state]
**When**: [Action that previously triggered bug]
**Then**: [Expected correct behavior]

**Test Data**: [Specific data needed]

---

#### Scenario 2: [Edge Case 1]

**Given**: [Edge case condition]
**When**: [Action]
**Then**: [Expected behavior]

---

#### Scenario 3: [Regression Test - Feature A]

**Given**: [State related to feature A]
**When**: [Action that should still work]
**Then**: [Expected unchanged behavior]

---

[Add more scenarios as needed - aim for ≥80% coverage of affected code paths]

### Test Coverage

- **Unit Tests**: [List key unit tests needed]
  - Test 1: [Description]
  - Test 2: [Description]

- **Integration Tests**: [List integration tests needed]
  - Test 1: [Description]
  - Test 2: [Description]

- **Manual Testing**: [List manual test cases]
  - Test 1: [Description]
  - Test 2: [Description]

### Success Criteria

- [ ] All reproduction steps from "Bug Symptoms" section now pass
- [ ] All new test scenarios pass
- [ ] All existing tests still pass (no regression)
- [ ] Edge cases handled correctly
- [ ] Performance impact acceptable (if applicable)
- [ ] Fix verified in [environment]

## Regression Prevention *(mandatory)*

<!--
  ACTION REQUIRED: Identify measures to prevent similar bugs in the future
-->

### Similar Bug Patterns

1. **Pattern**: [Description of similar issue that could occur elsewhere]
   - **Locations to Check**: [Other code locations with similar pattern]
   - **Action**: [What should be done]

2. **Pattern**: [Another similar pattern]
   - **Locations to Check**: [Where else to look]
   - **Action**: [Preventive action]

### Detection Improvements

- **Monitoring**: [New alerts/monitoring to add]
- **Validation**: [New validation rules to implement]
- **Testing**: [New test categories to add to test suite]
- **Code Review**: [Specific items to add to review checklist]

### Process Improvements

- [ ] Update coding guidelines to prevent this pattern
- [ ] Add linting rule to catch this automatically
- [ ] Update architecture decision records (ADRs)
- [ ] Add documentation about this pitfall
- [ ] Schedule tech debt item to refactor similar code

## Dependencies & Constraints *(if applicable)*

<!--
  Include this section only if there are significant dependencies or constraints
-->

### Dependencies

- **Upstream Dependencies**: [Libraries, services, or systems this fix depends on]
- **Downstream Impact**: [What depends on the code being fixed]
- **Coordination Required**: [Teams/services that need to coordinate]

### Constraints

- **Technical Constraints**: [Technology limitations]
- **Timeline Constraints**: [Deadlines, release schedules]
- **Resource Constraints**: [Team availability, tooling]
- **Compatibility Constraints**: [Backwards compatibility, API contracts]

### Migration Plan *(if needed)*

[If fix requires data migration or gradual rollout, describe the plan]

## Fix Implementation Tracking *(optional)*

<!--
  This section will be populated during implementation
  Remove if using external tracking system
-->

### Implementation Checklist

- [ ] Root cause confirmed through testing
- [ ] Fix approach reviewed and approved
- [ ] Code changes implemented
- [ ] Unit tests written and passing
- [ ] Integration tests written and passing
- [ ] Manual testing completed
- [ ] Code review completed
- [ ] Documentation updated
- [ ] Regression tests added
- [ ] Fix deployed to [environment]
- [ ] Monitoring confirms fix is working

### Verification Results

[To be filled during/after implementation]

- **Fix Deployed**: [Date/Time]
- **Verification Status**: [Pass/Fail]
- **Performance Impact**: [Measured impact]
- **Regression Check**: [Status]

## Knowledge Base & Lessons Learned *(mandatory)*

<!--
  ACTION REQUIRED: Capture knowledge for future reference
-->

### Key Learnings

1. **Technical Learning**: [What did we learn about the system/technology]

2. **Process Learning**: [What did we learn about our development/testing process]

3. **Communication Learning**: [What did we learn about coordination/communication]

### Documentation Updates Needed

- [ ] Update architecture docs: [What to document]
- [ ] Update API docs: [What to document]
- [ ] Update troubleshooting guides: [What to add]
- [ ] Update onboarding materials: [What to include]

### Prevention Measures

**Short-term** (Immediate actions):
- [Action 1]
- [Action 2]

**Long-term** (Process/architectural improvements):
- [Improvement 1]
- [Improvement 2]

### Related Bugs/Issues

- [Link to related bug #1]: [Brief description]
- [Link to related bug #2]: [Brief description]

---

## Validation Checklist

<!--
  This checklist is auto-generated and should be reviewed before proceeding to /speckit.plan
-->

### Quality Gates

- [ ] **GATE 1: Bug Reproducibility** - Can reproduce bug 100% of the time with provided steps
- [ ] **GATE 2: Root Cause Validation** - Root cause is confirmed with evidence, not just hypothesis
- [ ] **GATE 3: Impact Quantification** - All impact dimensions are filled with measurable data
- [ ] **GATE 4: Fix Strategy Completeness** - At least 2 fix options provided with tradeoff analysis
- [ ] **GATE 5: Testing Strategy** - Test scenarios cover ≥80% of affected code paths
- [ ] **GATE 6: Knowledge Capture** - Lessons learned and prevention measures documented

### Content Quality

- [ ] No [NEEDS INVESTIGATION] markers remain (or ≤3 with specific questions)
- [ ] All mandatory sections completed
- [ ] Evidence provided for all claims
- [ ] Severity assessment is objective and justified
- [ ] Fix strategy is concrete and actionable

### Readiness for Next Phase

- [ ] Ready for `/speckit.plan` - All quality gates passed
- [ ] Requires `/speckit.clarify` - Has NEEDS INVESTIGATION markers that need resolution
- [ ] Requires additional investigation - Missing critical information

---

**Next Steps**:
- If all quality gates pass → Proceed to `/speckit.plan`
- If NEEDS INVESTIGATION markers exist → Use `/speckit.clarify`
- If major gaps exist → Continue investigation before planning
