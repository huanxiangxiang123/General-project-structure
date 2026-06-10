---
name: lt2-pipeline
description: LT2 项目开发流水线 — 唯一入口。自动检测项目状态，三种模式覆盖：新建项目 / 扩展功能 / 代码维护。
trigger:
  - 开始项目
  - 启动开发
  - 继续开发
  - 开发流程
  - 新项目
  - pipeline
  - 流水线
  - 全流程
  - 加功能
  - 新功能
  - 扩展
  - 修bug
  - 修复
  - 维护
  - 重构
---

# LT2 开发流水线

**唯一入口**。你不知道内部有几个 Skill、先后顺序是什么——只需运行此命令，流水线自动检测项目状态并选择合适模式推进。

---

## Phase 0：状态检测 & 模式选择

### 0.1 检测项目状态

```
扫描规则：
  app/backend/ 下无 Controller 且 app/frontend/ 下无页面文件
      → 🆕 新建模式

  app/backend/ 和 app/frontend/ 已有代码，用户要追加功能
      → ➕ 扩展模式

  app/backend/ 和 app/frontend/ 已有代码，用户要修 bug / 改代码
      → 🔧 维护模式
```

### 0.2 读取 CLAUDE.md

获取项目结构和技术栈信息，特别是后端架构（单后端 / 多后端）。

### 0.3 读取 PROGRESS.md（如存在）

了解当前开发进度——哪些模块已完成、哪些进行中。这是「继续开发」时判断断点的依据。

### 0.4 展示状态并确认模式

```
📊 项目状态检测
─────────────────────────────
📄 需求文档 (PRD.md)           ✅ / ❌
📄 布局讨论 (LayoutOutline.md) ✅ / ❌
📄 UI 提示词 (DesignPrompts.md) ✅ / ❌
🎨 前端代码 (app/frontend/)     ✅ / ❌
📐 设计文档 (docs/specs/)       ✅ / ❌
🗄️ 数据库脚本 (SqlInit.sql)     ✅ / ❌
📐 开发计划 (DevelopmentPlan.md) ✅ / ❌
📊 进度追踪 (PROGRESS.md)       ✅ / ❌

🏗️ 后端架构：{检测结果}

📍 当前状态：{总结}

请选择模式：
  🆕 新建项目 → 从零开始
  ➕ 扩展功能 → 追加新模块
  🔧 代码维护 → 修 bug / 重构
```

如果用户意图明确（如"加评论功能"、"修登录过期bug"），自动判断模式，只确认一次。

---

## 🆕 新建模式

> 前端先行 → 需求可视化 → 后端实现。完整流水线。

```
Phase 1  /project-manager  → PRD.md + LayoutOutline.md
Phase 2  /ui-designer      → DesignPrompts.md（L1 → L2 → L3）
Phase 3  人工              用户去外部平台生成前端代码
Phase 3b /frontend-init    → 规范化前端 + PRD 对齐检查
Phase 4  /tech-lead        → ModuleDesign + DataModel + APIDesign + SqlInit + DevelopmentPlan
Phase 5  多 Agent 并行     基础模块串行 → 无耦合模块并行（按后端归属分发 dev skill）
Phase 6  联调收尾          全链路验收 → 清理死数据 → 边界测试
```

### Phase 5 多 Agent 并行开发

前置检查：设计文档齐全 + 数据库可连 + 后端可启动 + 前端就绪。

1. 读取 `DevelopmentPlan.md` 和 `ModuleDesign.md`，识别模块依赖关系
2. 基础模块（被依赖模块，如 auth）→ **串行**完成
3. 无耦合模块 → **并行**启动多个 Agent 同时开发
4. 每个 Agent 内部闭环：后端端点 → curl 验证 → 替换前端死数据
5. 多后端项目：根据模块的「后端归属」分发到 `/backend-dev` 或 `/backend-dev-python`

**每完成一个并行组暂停确认。** 进度实时写入 `PROGRESS.md`。

---

## ➕ 扩展模式

> 已有项目追加新功能。聚焦增量，只在必要阶段介入。

```
Step E1  需求对齐       1 轮对话 → 更新 PRD.md（追加新功能）
Step E2  UI 补充（按需） 如有新页面 → 补充 DesignPrompts.md
Step E3  前端补充（按需） 人工生成新页面 → /frontend-init 规范化
Step E4  增量技术设计    /tech-lead → 更新所有设计文档
Step E5  多/单 Agent 开发 无耦合并行，有依赖串行
Step E6  新老联调验证    新功能验证 + 老功能回归
```

---

## 🔧 维护模式

> 修 bug / 局部重构 / 小改动。不启动流水线，单 Agent 精准闭环。

| 场景 | 示例 |
|------|------|
| 修 bug | "登录过期后页面没跳转" |
| 小改动 | "把用户名长度限制改成 50" |
| 局部重构 | "把认证逻辑从 Controller 抽到 Service" |
| 跨后端改动 | "Agent 返回格式加字段，Spring Boot 侧同步适配" |

流程：

```
Step M1  定位 → Agent 读代码，定位问题/改动点，梳理影响范围
Step M2  修改 → 最小 diff，不改无关代码。多后端项目：先改被调用方
Step M3  验证 → curl 验证（后端）/ 检查前端表现 / 回归受影响老功能
Step M4  汇报 → 文件变更清单 + 验证结果 + 设计文档同步提示
```

### 执行纪律

- **最小 diff**：只改和问题相关的代码，不顺手重构
- **先读再改**：必须先理解上下文再动手
- **改动即验证**：改完立刻验证
- **回归意识**：检查改动影响了哪些调用方
- **设计文档同步**：如影响接口契约或数据模型，同步更新 `docs/specs/`

---

## PROGRESS.md 管理

lt2-pipeline 负责 `docs/milestones/PROGRESS.md` 的创建和维护。跨会话通过 PROGRESS.md 续接——「继续开发」时读取它来判断断点。

进度文件格式由 pipeline 管理，子 skill 只负责在完成端点/模块后汇报，pipeline 统一写入。

---

## 多后端项目规则

当 CLAUDE.md 定义了多个后端时：

- **Phase 0**：检测所有后端的存在性和结构规范性
- **Phase 4**：tech-lead 为每个模块/接口标注后端归属
- **Phase 5**：根据归属分发到 `/backend-dev`（Java）或 `/backend-dev-python`（Python）
- **跨后端依赖**：被调用方先于调用方开发
- **维护模式**：先改被调用方 → 验证 → 再改调用方 → 全链路回归
