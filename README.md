# 项目开发起始模板

> 新项目从这里开始。拷走 → 填 CLAUDE.md → `/dev-pipeline` 启动开发。

---

## 目录结构

```
project-root/
├── docs/
│   ├── requirements/        # 需求文档（PRD、用户故事）
│   ├── specs/               # 技术规格（API 设计、架构决策、数据模型）
│   └── milestones/          # 迭代计划、发布记录、进度追踪
├── design/
│   ├── mockups/             # 页面原型、线框图
│   ├── assets/              # 图标、图片、字体（设计源文件）
│   └── style-guide/         # 设计规范、UI 提示词
├── app/
│   ├── frontend/            # 前端脚手架（package.json、vite.config.ts 放这里）
│   ├── backend/             # 后端脚手架（pom.xml / go.mod / requirements.txt 放这里）
│   └── database/
│       └── SqlInit.sql      # 建表 DDL + 初始演示数据
├── .claude/
│   ├── skills/              # AI 协作 Skill 集（7 个 Skill，开箱即用）
│   └── standards/           # 公共工程规范（被 backend-dev-java 系列引用）
├── CLAUDE.md                # 项目级 AI 协作指引（技术栈、约定、命令）
├── CLAUDE.local.md          # 本地个人配置（不提交 Git）
├── .gitignore               # 排除 CLAUDE.local.md 等本地文件
└── README.md                # 本文件
```

---

## 快速开始

### 1. 拷走模板

```bash
cp -r agent/ my-new-project/
cd my-new-project/
```

### 2. 填写 CLAUDE.md

打开 [`CLAUDE.md`](CLAUDE.md)，填写：
- 项目简介（一句话 + 目标用户）
- 技术栈（前端框架、后端语言、数据库）
- 后端架构（单后端还是多后端？各负责什么？）
- 常用命令

### 3. 启动 AI 开发流水线

```bash
/dev-pipeline
```

AI 自动检测项目状态，选择模式开始干活。

---

## 内置 Skill 集

| Skill | 作用 |
|-------|------|
| `dev-pipeline` | 🚪 唯一入口，状态检测 + 项目类型判断 + 模式路由 |
| `project-manager` | 📋 需求访谈 → 替代方案 → PRD + 页面布局 + self-review |
| `ui-designer` | 🎨 分层 UI 提示词（L1→L2→L3） |
| `frontend-init` | 🔧 规范化前端代码 + PRD 对齐 |
| `tech-lead` | 🏗️ 模块划分 → 数据模型 → API 设计 → 开发计划 |
| `backend-dev-java` | ☕ Java Spring Boot 逐端点 TDD 开发 |
| `backend-dev-python` | 🐍 Python FastAPI 逐端点 TDD 开发 |
| `code-review` | 🔍 三阶段审查：Spec 合规 → 代码质量 → 安全 |
| `ship` | 🚀 发布流程：测试 → review → changelog → PR |
| `writing-skills` | 📝 教你编写 Skill 的 meta-skill |

> `backend-dev-java` 和 `backend-dev-python` 共享 `standards/backend-dev-standards.md`（公共工程规范：TDD 铁律、调试铁律、日志、注释、硬编码杜绝等）。
>
> 工程哲学见 [.claude/skills/ETHOS.md](.claude/skills/ETHOS.md)。详细架构说明见 [.claude/skills/ARCHITECTURE.md](.claude/skills/ARCHITECTURE.md)

---

## 核心流程

```
前端先行（Web全栈项目）→ 需求确定 → 数据库设计 → TDD 后端开发
纯后端项目跳过前端阶段，用 API 文档 + curl 替代页面可视化
```

1. **产品沟通** — 澄清需求，讨论替代方案，产出 PRD 和页面布局
2. **UI 设计**（按需） — 生成分层提示词，生成前端代码
3. **前端规范化**（按需） — 补路由、拦截器、目录规范，检查与 PRD 的一致性
4. **技术设计** — 看前端/API 定数据模型和接口，划分模块，制定开发计划
5. **并行开发** — 无耦合模块多 Agent 同时开工，基础模块串行
6. **联调收尾** — 全链路验收，清理死数据

---

## 三种工作模式

| 你说 | → AI 选 |
|------|---------|
| 「启动一个新项目」 | 🆕 新建 — 完整流水线（纯后端自动跳过前端阶段） |
| 「加一个 XX 功能」 | ➕ 扩展 — 增量叠加，E4 强制闸门 |
| 「修 XX bug」 | 🔧 维护 — 四阶段调试闭环（M1 根因→M2 修复→M3 验证→M4 汇报） |

---

## 文件去向

开发过程中各 Skill 产出落点：

| 产出 | 位置 | 谁产生 |
|------|------|--------|
| 需求文档 | `docs/requirements/PRD.md` | project-manager |
| 页面布局 | `design/style-guide/LayoutOutline.md` | project-manager |
| UI 提示词 | `design/style-guide/DesignPrompts.md` | ui-designer |
| 前端现状 | `docs/milestones/FRONTEND_STATUS.md` | frontend-init |
| 模块划分 | `docs/specs/ModuleDesign.md` | tech-lead |
| 数据模型 | `docs/specs/DataModel.md` | tech-lead |
| API 设计 | `docs/specs/APIDesign.md` | tech-lead |
| 开发计划 | `docs/milestones/DevelopmentPlan.md` | tech-lead |
| 数据库脚本 | `app/database/SqlInit.sql` | tech-lead |
| 进度追踪 | `docs/milestones/PROGRESS.md` | dev-pipeline |

---

## 记忆系统（四层架构）

> 新 AI 会话自动加载，无需每次重新探索项目。优先级从低到高，后加载的覆盖前者。

```
Layer 2   ~/.claude/CLAUDE.md       个人设定    我是谁，偏好什么，跨项目复用
Layer 3   <project>/CLAUDE.md       项目核心    技术栈、架构、命名规范、常用命令、避坑指南
Layer 4   <project>/CLAUDE.local.md 本地私密    本地路径、测试账号、密钥（不提交 Git）
记忆层     memory/                    AI 笔记本   AI 边用边学，跨会话自动保留
```

### 各层职责

| 层 | 文件 | Git | 放什么 |
|----|------|-----|--------|
| 用户级 | `~/.claude/CLAUDE.md` | 不提交 | 角色、编码习惯、交互偏好、项目结构约定 |
| 项目级 | `<project>/CLAUDE.md` | ✅ 提交 | 项目简介、技术栈、架构设计、命名规范、常用命令、避坑指南 |
| 本地级 | `<project>/CLAUDE.local.md` | ❌ `.gitignore` | 本地路径、数据库密码、测试账号、API Key |
| 记忆层 | `~/.claude/projects/<hash>/memory/` | 不提交 | 架构决策、反馈偏好、项目模式（AI 自动维护） |

### 原则

- **从大到小**：先描述项目全貌，再深入模块和组件
- **简洁可执行**：规则直接、明确、不给 AI 留模糊空间
- **只写不变的**：架构决策、约定规范、避坑指南。不写密钥和过时内容
- **新不写旧**：CLAUDE.md 不写 PROGRESS.md 已记录的进度信息
- **后加载覆盖前加载**：项目级覆盖用户级，本地级覆盖项目级。记忆补充但不覆盖规则

### CLAUDE.local.md 示例

```markdown
# 本地个人配置

## 本地路径
- 项目路径：D:\projects\my-app
- JDK 路径：C:\Program Files\Java\jdk-17

## 数据库
- MySQL 用户名：root
- MySQL 密码：mypassword123
- 数据库名：my_app_db

## 测试账号
- 测试用户：testuser / 123456

## API Key（不提交 Git）
- OpenAI API Key：sk-xxxxxxxxxxxxxxxxxxxx
```

