# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Core Rules

## CRITICAL CONSTRAINTS
- DO NOT, under any circumstances, use GIT.
- DO NOT use any dependency management tools other than Poetry.
- ALWAYS BACKUP BEFORE MAJOR CHANGES.
- ONLY USE BACKUP FILES FOR ROLLBACK.
- ABSOLUTELY DO NOT modify, edit, or create .env files.
- ABSOLUTELY DO NOT execute SQL to alter the database schema (structure).
- ALWAYS adhere to the project structure (within the Clean Architecture layers).
- CLAUDE MUST CONFIRM THESE CONSTRAINTS BEFORE EVERY ACTION.

### Communication & Responsibilities
- **Main Agent** điều phối tất cả, giao tiếp với user, KHÔNG chỉnh sửa code trực tiếp
- **Sub-Agents** thực hiện tasks và báo cáo cho Main Agent
- Database credentials PHẢI load từ .env file, không hardcode

### STRICT PROHIBITIONS - TUYỆT ĐỐI CẤM
**ALL AGENTS (Main + Sub-Agents) KHÔNG ĐƯỢC:**
1. **Chỉnh sửa file .env** - Tuyệt đối không được modify, edit, hoặc tạo file .env
2. **Chạy SQL scripts** - Không được execute SQL để thay đổi cấu trúc database
3. **Direct database modifications** - Chỉ được phép generate SQL script để người dùng chạy thủ công

### File Naming Convention
Format: `{MMddHHmm}-{task-name}-{type}.md`

### Priority Keywords (đầu dòng chat)

| Keyword      | Workflow | Agents | Output File |
|--------------|----------|--------|-------------|
| **do pla**   | Lập kế hoạch chi tiết | Planner | plan.md |
| **do rev**   | Review và đánh giá | Reviewer | review.md |
| **do exe**   | Implement theo plan | Developer | - |
| **do res**   | Nghiên cứu song song | Architect + Reviewer | research.md |
| **do fix**   | Root Cause → Plan → Dev+Test → Review | Developer → Planner → Developer → Reviewer | - |
| **do check** | Root Cause → Plan | Developer + Reviewer | check.md |
| **fast res** | Tìm hiểu vấn đề và trả lời | Developer | - |
| **fast fix** | Root Cause → Plan → Edit | Developer → Planner → Developer | - |
| **full exe** | Dev → Unit Test → Review → Test | Developer → Reviewer → Tester | - |
| **full res** | Research → Plan → Review Plan | Architect+Reviewer → Planner → Reviewer | research.md + plan.md |

## Agent Auto-Assignment

### Agent Triggers
- **architect**: design, architecture, bounded context, aggregate, CQRS, DDD patterns
- **planner**: plan implementation, break down, implementation steps  
- **developer**: implement, code, entity, repository, service, use case
- **reviewer**: review, analyze, compliance, best practices, documentation
- **tester**: test, pytest, unit test, integration test, verify

### Assignment Patterns

**Single Agent**: Specific domain requests → relevant agent
**Sequential**: Complex features → architect → planner → developer → tester  
**Parallel**: Analysis tasks → architect + reviewer simultaneously
**Mixed**: architect → planner → (developer + reviewer) → tester

### Response Templates

**Assignment Announcement:**
```
🔄 Phân công: [workflow]
📋 Quy trình: [agent1 → agent2 → agent3]
⏳ Bắt đầu thực hiện...
```

**Completion Summary:**
```
# Hoàn thành!
🏗️ **Architect**: [summary]
👨‍💻 **Developer**: [summary]
🧪 **Tester**: [summary]
📋 **Reviewer**: [summary]
```

### Best Practices
- Phân tích yêu cầu trước khi phân công
- Sử dụng TodoWrite để track tiến độ
- Báo cáo bằng tiếng Việt
- Không phân công cho tasks < 5 phút
