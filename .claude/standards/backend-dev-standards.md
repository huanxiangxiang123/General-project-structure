# 后端开发公共工程规范

> 被 `backend-dev-java` 和 `backend-dev-python` 引用。定义所有后端开发通用的工程纪律，与技术栈无关。

---

## 执行纪律

### 每次只做一个端点

- 禁止一次生成多个端点的代码
- 当前端点的验证全部通过后，才进入下一个
- 如果当前端点卡住，停下来和用户讨论，不要跳过

### 前后端对齐

- 每个端点的请求/响应格式必须与前端已有的数据结构和交互逻辑一致
- 实现前先读前端相关代码（mock 数据、API 调用、类型定义），确认契约
- 如发现前端期望与后端设计冲突，先和用户确认再动手

### 代码精简

- 接口层只做参数接收 + 调用业务层 + 返回
- 不写"以防万一"的代码——当前端点不需要的字段、逻辑一律不留

---

## TDD 铁律

**NO PRODUCTION CODE WITHOUT A FAILING TEST FIRST**

- 写任何实现代码前，先写一个失败的测试
- 必须亲眼看到测试失败（证明测试测了正确的东西，而非误打误撞通过）
- 然后写最小代码让测试通过
- 看到测试通过后，重构清理
- 在写测试之前写的任何实现代码——删掉，从头开始。不保留为"参考"，不"改编"，不看

### RED-GREEN-REFACTOR 循环

```
RED    → 写失败的测试（一个测试，只测一个行为）
  ↓  验证失败：运行测试，确认失败原因是对的（不是语法错误或别的 bug）
GREEN  → 写最小代码让测试通过（不写多余逻辑）
  ↓  验证通过：运行全部测试，确认全部绿色
REFACTOR → 清理代码，保持测试绿色
  ↓
提交
```

### 必须 TDD 的场景

- 新功能 → **TDD**
- Bug 修复 → **TDD**（先写回归测试复现 bug）
- 重构 → **TDD**（先确保现有测试覆盖）
- 行为变更 → **TDD**

唯一例外（需用户明确确认）：一次性原型、框架生成的脚手架代码、纯配置文件。

### 防开脱检查

以下想法出现时 STOP——你在开脱：

- "这个太简单了不需要测试" → 简单 bug 也有根因
- "先写实现回头再补测试" → 违反铁律。回头 = 永远不会
- "这次特殊情况跳过 TDD" → 每次特殊情况都是开脱
- "curl 验证就够了" → curl 是集成验证，TDD 是单元保障，两者互补不替代

---

## 调试铁律

**NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST**

没完成根因调查之前，不能提修复方案。症状修复 = 失败。

### 四阶段调试

**Phase 1 — 根因调查（必须完成才能进入 Phase 2）**

1. **仔细读错误消息** — 不要跳过堆栈。错误消息往往包含精确的解决方案
2. **稳定复现** — 找到精确的触发条件和步骤。不能稳定复现 → 收集更多数据，不要猜
3. **检查最近的变更** — `git diff` 看最近改了什么。新依赖、配置变更、环境差异
4. **多组件系统加诊断日志** — 每层边界记录输入/输出数据，逐层缩小范围

**Phase 2 — 分析**

1. 基于 Phase 1 的证据提出假设
2. 用新的证据验证或推翻假设
3. 确认根因（不能确认 → 回到 Phase 1 收集更多证据）

**Phase 3 — 修复**

- 最小 diff，不改无关代码
- 先写回归测试（遵循 TDD 铁律）
- 多后端项目：先改被调用方 → 验证 → 再改调用方

**Phase 4 — 防止复发**

- 确认回归测试通过
- 为什么之前没发现？补足测试/日志/监控缺口

### 不可跳过的场景

- 测试失败、生产 bug、意外行为、性能问题、构建失败、集成问题
- **尤其在时间紧迫时** — 紧急情况最容易被诱惑去猜
- **尤其在"看起来很简单的修复"时** — 简单 bug 也有根因

### 防开脱检查

- "试一下这个 fix 看看行不行" → 你在猜，不是调查
- "我 80% 确定是这个问题" → 80% = 20% 引入新 bug
- "先改掉这几个明显的问题" → 明显 ≠ 根因

---

## 杜绝硬编码

一切可变的、可复用的值都不允许以字面量直接出现在逻辑代码中：

| 类型 | 不允许 | 处理方式 |
|------|--------|---------|
| 魔法字符串 | `"admin"`、`"完成"`、`"Bearer "` | 常量或枚举 |
| 魔法数字 | `1`/`0` 状态码、`3` 超时秒数 | 命名常量 |
| 固定值集合 | 用 `int`/`string` 表达的类型/状态 | 枚举 |
| 环境相关值 | 写死的 URL、路径、开关 | 环境变量 / 配置文件 |
| 错误消息 | 散落在各处的文案 | 集中到错误码文件/枚举 |

优先把**出现两次以上**的值抽出来。

---

## 面向维护编写

写每一行代码时默认维护者是"三个月后的自己"：

- **命名自解释**。一眼看懂意图，不需要注释翻译。
- **单一职责**。每个方法只做一件事。方法名里出现"和/并且"，拆成两个。
- **DRY**。同一段逻辑出现第二次时就提取。校验逻辑、响应组装、时间格式化各归一处。
- **变更收敛**。改一个业务规则只需改一个地方。如果改了 A 文件还要改 B 文件，说明耦合了。

---

## 日志（强制）

**不允许出现零日志的业务代码文件。** 没有日志的代码是黑盒——出问题只能靠猜。

### 日志级别速查

| 级别 | 场景 | 示例 |
|------|------|------|
| `error` | 需人工介入的错误 | DB 连接失败、第三方调用失败、堆栈异常 |
| `warn` | 业务异常但可降级 / 用户可自行纠正 | 用户名不存在、密码错误、权限不足 |
| `info` | 正常业务流程的关键节点 | 登录成功、创建订单、状态变更 |
| `debug` | 开发调试中间值 | SQL 参数绑定、查询结果数量、循环中间态 |

### 日志铁律

- **禁止打印敏感数据原文**：密码、Token、身份证号不得出现在日志中，可打印 `userId` 等非敏感标识替代
- **禁止使用字符串拼接**，必须用参数化（避免日志框架优化失效）
- **异常必须带堆栈**：`log.error("msg", e)` 而非 `log.error("msg" + e.getMessage())`

> 具体语法和注解（如 Java 的 `@Slf4j`、Python 的 `logger = logging.getLogger(__name__)`）见各语言 skill。

---

## 代码注释（强制）

下列注释**必须写**，不允许出现零注释的代码文件：

| 层级 | 必须包含的注释 |
|------|--------------|
| DDL / Migration | 每个表 `COMMENT`；每个字段 `COMMENT`，说明业务含义和取值范围 |
| Entity / Model | 类级注释（对应哪张表/什么业务实体）；非自解释字段的注释 |
| 数据访问层 | 每个自定义查询方法的注释（做什么查询、返回什么、参数含义） |
| Service 接口 | 每个方法完整注释：参数、返回值、异常、一句话描述业务目的 |
| Service 实现 | **步骤注释**（见下方"步骤注释"节）+ 非显而易见的业务逻辑上方加注释，说明**为什么**这样做 |
| Controller / Router | 类级/模块级注释说明职责范围；每个端点注释说明业务用途；非纯透传的方法写步骤注释 |
| DTO / Schema | 每个字段注释说明其含义和是否必填 |
| 配置/常量/枚举 | 每个常量/枚举值注释说明其含义及使用场景 |

### 步骤注释（强制）

方法实现体内部必须按逻辑步骤分段，每个步骤前加一行注释说明**这一步做什么**。目的是让维护者（三个月后的自己）无需逐行推理就能快速定位到目标步骤。

**规则**：
- **粒度**：一个步骤 = 一个逻辑阶段（如"校验参数"、"查询数据库"、"组装返回"），不是每一行代码
- **格式**：`// Step N: 该步骤做什么` 或 `// 该步骤做什么`（语言无关——Java 用 `//`，Python 用 `#`）
- **位置**：写在对应代码块的上方，独占一行，与代码块之间不留空行
- **适用范围**：所有非纯透传的方法实现——Service 层方法、包含逻辑的 Controller 方法、复杂的 Mapper/DAO 方法

**正例**（维护者一眼看清流程）：
```java
public void processWordFeedback(Long userId, Long wordId, Boolean known) {
    // Step 1: 查询用户对该单词的学习进度
    UserWordProgress progress = progressMapper.selectByUserAndWord(userId, wordId);

    // Step 2: 无进度记录则新建，有则更新认识次数
    if (progress == null) {
        progress = new UserWordProgress();
        progress.setUserId(userId);
        progress.setWordId(wordId);
        progress.setKnownCount(known ? 1 : 0);
        progressMapper.insert(progress);
    } else {
        if (known) {
            progress.setKnownCount(progress.getKnownCount() + 1);
        }
        progressMapper.updateById(progress);
    }

    // Step 3: 满足条件时触发 AI 出题（认识 ≥ 3 次）
    if (progress.getKnownCount() >= 3) {
        generateExercise(userId);
    }
}
```

**反例**（零步骤注释——维护者必须逐行推理）：
```java
public void processWordFeedback(Long userId, Long wordId, Boolean known) {
    UserWordProgress progress = progressMapper.selectByUserAndWord(userId, wordId);
    if (progress == null) {
        progress = new UserWordProgress();
        progress.setUserId(userId);
        progress.setWordId(wordId);
        progress.setKnownCount(known ? 1 : 0);
        progressMapper.insert(progress);
    } else {
        if (known) {
            progress.setKnownCount(progress.getKnownCount() + 1);
        }
        progressMapper.updateById(progress);
    }
    if (progress.getKnownCount() >= 3) {
        generateExercise(userId);
    }
}
```

**Python 正例**：
```python
async def process_word_feedback(user_id: int, word_id: int, known: bool) -> dict:
    # Step 1: 查询用户对该单词的学习进度
    progress = await db.fetch_progress(user_id, word_id)

    # Step 2: 无进度记录则新建，有则更新认识次数
    if progress is None:
        progress = await db.insert_progress(user_id, word_id, 1 if known else 0)
    elif known:
        await db.increment_known_count(user_id, word_id)

    # Step 3: 满足条件时触发 AI 出题（认识 ≥ 3 次）
    if progress["known_count"] >= 3:
        await generate_exercise(user_id)

    return progress
```

### 注释原则

- 公开接口 → 写"给调用方看的"：参数要求、返回值含义、可能抛出的异常
- 内部实现 → **步骤注释**说明"这一段做什么"（结构导航，快速定位）；"为什么"注释说明"为什么这样做"（决策背景，如业务规则出处、边界条件原因、临时 workaround 理由）。两者互补——简单步骤只需步骤注释，涉及业务规则或边界处理时两者都写
- DDL、DTO、Entity → 写"字段是什么"
- 简单 getter/setter/赋值/透传 → 不需要注释

---

## 端点实现顺序

以 `docs/milestones/DevelopmentPlan.md` 的里程碑和排序为基准：

1. **无依赖的优先** — 不需要其他端点支撑的先做
2. **数据表依赖排序** — 被其他表外键引用的表先建
3. **认证闭环优先** — 如果系统需要登录，优先完成认证端点
4. **前端页面顺序对齐** — 优先实现前端已完成的页面所需接口
5. **统计/聚合类最后** — 依赖多表数据的统计查询排在最后

每次启动 skill 时，从 APIDesign.md 提取对应端点并按依赖排序，与用户确认本次会话要完成的端点及顺序。

---

## 进度追踪

- 每次完成一个端点后，在对话中更新进度
- 记录当前端点的 curl 验证结果
- 更新 `docs/milestones/PROGRESS.md` 中对应端点的状态
