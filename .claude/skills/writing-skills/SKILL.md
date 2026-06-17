---
name: writing-skills
description: 教你如何编写和修改 LT2 Skill —— meta-skill，用于创建新 Skill 或改进已有 Skill，遵循 LT2 的 Skill 设计规范。
trigger:
  - 创建skill
  - 写skill
  - 改skill
  - 新建skill
  - 修改skill
  - 写技能
  - 创建新技能
---

# 编写 Skill 指南

教你如何写一个符合 LT2 规范的新 Skill 或修改已有 Skill。

---

## Skill 的设计原则

### 一条 Skill 只做一件事

- 职责单一，边界清晰
- 如果描述里出现"和/并且"，考虑拆成两个
- 用户一秒看名字就知道什么时候用它

### 流程可执行，不写散文

- Skill 是给 AI 执行的指令，不是给人读的教程
- 每一步 AI 能直接照做，不需要自己推理
- 用检查清单（checklist）+ 代码块，不用大段散文

### 硬闸门明确

- 哪一步不完成禁止往下走？用 **硬闸门** 标注
- 例如："测试不通过 → 终止发布"
- 例如："M1 未完成 → 禁止进入 M2"

### 防开脱检查

- 列出 AI 常用的合理化借口，直接写"以下想法 = STOP"
- 例如："这个太简单了不需要设计" → STOP
- 例如："先写实现回头补测试" → STOP

---

## Skill 文件格式

### Frontmatter（必须）

```yaml
---
name: skill-name               # 英文字母+连字符，用于 /skill-name 调用
description: 一句话描述职责    # AI 判断是否匹配时使用
trigger:                       # 触发词列表（可选，但推荐）
  - 中文触发词1
  - 中文触发词2
  - English trigger
dependency: 需要依赖的前置 Skill（可选）
---
```

### 正文结构

```markdown
# Skill 中文名

一句话概述。

---

## 前置条件

- 需要的文件/状态

---

## 工作流

### Phase 1：XXX
### Phase 2：YYY

每 Phase 包含：
- 目标
- 流程（编号步骤）
- 产出
- 确认点（🔒）

---

## 执行纪律

- 规则 1
- 规则 2
```

### 引用标准规范

引用 `standards/` 下的公共规范，不复制原文：

```markdown
> **TDD 铁律**：完整规则见 [backend-dev-standards.md](../standards/backend-dev-standards.md#tdd-铁律)。
```

---

## 测试你的 Skill

### 方法：场景验证

用以下场景手动走一遍你的 Skill：

1. **正常路径** — 用户按预期使用，Skill 能引导完成
2. **异常路径** — 用户走了一半改了主意，Skill 能优雅退出
3. **边界条件** — 必要文件缺失时 Skill 的提示是否清晰
4. **防开脱** — AI 会不会找到理由跳过关键步骤？如果有，加防开脱检查

### 方法：检查引用路径

```bash
# 检查 Skill 中引用的文件路径是否可达
grep -r "\[.*\]\(.*\)" .claude/skills/<your-skill>/SKILL.md
```

---

## 何时用 trigger vs 用户主动调用

| 方式 | 适用 |
|------|------|
| **trigger** | 用户常说的词（中文+英文），AI 听到后自动激活 |
| **dependency** | 被其他 Skill 作为前置条件引用 |
| **手动调用** | 不常用但重要的 Skill，用户在需要时自己 `/skill-name` |

trigger 不宜过多（3-8 个），过少匹配不到，过多误触发。

---

## 检查清单

写完 Skill 后自查：

- [ ] 名字一眼看懂是干什么的
- [ ] 每条流程 AI 能直接执行，不需要推理
- [ ] 每个 Phase 有明确的产出和确认点
- [ ] 有前置条件说明
- [ ] 有防开脱检查阻止 AI 走捷径
- [ ] 引用 standards 而不是复制原文
- [ ] trigger 词覆盖了用户常用的说法
- [ ] 按场景走了一遍正常/异常/边界路径
