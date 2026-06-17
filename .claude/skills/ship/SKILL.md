---
name: ship
description: 发布流程 — 检测 base branch、运行测试、review diff、更新 CHANGELOG、提交、推送、创建 PR。
trigger:
  - 发布
  - 上线
  - 提PR
  - 合并
  - ship
  - 推送
  - 部署
  - 发版
  - 提交PR
  - create pr
  - push
  - deploy
---

# 发布流程 Skill

将当前分支的工作安全地合并到主分支。跑测试 → review → 写 changelog → 提 PR。

---

## 流程总览

```
Step 1  检测 base branch + 当前分支状态
Step 2  运行测试套件（必须全部通过）
Step 3  Review diff（自动触发 /code-review）
Step 4  更新 CHANGELOG
Step 5  用户选择：创建 PR / 直接合并
Step 6  推送 + 输出链接
```

---

## Step 1：检测状态

### 1.1 检测 base branch

```bash
# 尝试常见 base branch 名称
git branch -r | grep -E "origin/(main|master)$" | head -1
```

### 1.2 检测当前分支

```bash
git branch --show-current
```

如果当前分支就是 base branch，提示用户"你在主分支上，需要开新分支才能 ship"。

### 1.3 检查未提交变更

```bash
git status --porcelain
```

有未提交变更 → 提示用户先提交或 stash。

### 1.4 展示状态

```
📦 准备发布
═════════════════════════
分支：feature/xxx
Base：origin/main
未推送提交：{N} 个
变更文件：{M} 个
```

---

## Step 2：运行测试

从 `CLAUDE.md` 读取测试命令并运行：

```bash
# 根据项目技术栈自动选择（从 CLAUDE.md 读取）
# Java:  ./mvnw test
# Python: pytest
# 前端: npm test
```

**测试不过 = 终止发布。** 显示失败的测试并等待用户修复。

---

## Step 3：Review Diff

自动触发 `/code-review` skill 审查变更（加载 `.claude/skills/code-review/SKILL.md`）。

输出 review 结果，如有 Critical 问题 → 终止，等用户修复后重新发布。

---

## Step 4：更新 CHANGELOG

在 `CHANGELOG.md`（如不存在则创建）中追加本次发布条目：

```markdown
## [未发布] — YYYY-MM-DD

### 新增
- {用户可见的新功能}

### 修改
- {行为变更}

### 修复
- {bug 修复}

### 技术改进
- {重构、依赖升级等用户不可见的改进}
```

**CHANGELOG 写法原则**：
- 写给用户看，不是写给开发者看
- 描述"能做什么了"，不是描述"改了什么文件"
- 不写内部细节（"重构了 Controller"→ 这是 commit message，不是 changelog）
- 没有用户可见变更 → 写"版本号推进。本次无用户可见变更。"

---

## Step 5：选择发布方式

```
请选择发布方式：
  A) 创建 PR → 推送到 GitHub/Gitee，创建 Pull Request
  B) 直接合并 → 合并到 base branch 并推送（小项目/单兵作战推荐）
  C) 仅推送 → 只推送到远程，不合并
  D) 取消
```

### A) 创建 PR

```bash
git push origin <current-branch>
gh pr create --base <base-branch> --head <current-branch> --title "..." --body "..."
```

### B) 直接合并

```bash
git checkout <base-branch>
git merge <current-branch>
git push origin <base-branch>
```

合并前确认：
- ✅ 所有测试通过
- ✅ Review 无 Critical 问题

---

## Step 6：推送 & 汇报

执行用户选择的操作，输出结果：

```
✅ 发布完成
═════════════════════════
方式：{PR / 直接合并}
链接：{PR URL / 分支 URL}
```

---

## 执行纪律

- **Step 2 是硬闸门**：测试不通过，不进入后续步骤
- **Step 3 是硬闸门**：有 Critical review 问题，不进入后续步骤
- **最小发布范围**：一次 ship 只发一个分支的工作。不要顺手带上别的改动
- **分支安全**：直接合并前确认没有覆盖别人的提交（`git fetch origin && git log origin/<base>..HEAD` 确认只有自己的提交）
