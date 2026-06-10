# CLAUDE.md — AI 协作指引

> 本文档供 Claude Code 和项目成员使用。项目迭代过程中持续更新。

---

## 项目简介

<!-- 一句话描述项目是什么、给谁用 -->

**项目名称**：<!-- TODO -->

**一句话描述**：<!-- TODO -->

**目标用户**：<!-- TODO -->

---

## 技术栈

<!-- 技术选型确定后填写，未确定的标注「待定」 -->

| 维度 | 选型 | 备注 |
|------|------|------|
| 前端框架 | <!-- Vue 3 / React / Next.js / ... --> | |
| UI 方案 | <!-- Element Plus / Tailwind / Ant Design / ... --> | |
| 语言 & 框架 | <!-- Spring Boot / FastAPI / Go / ... --> | |
| ORM | <!-- MyBatis-Plus / SQLAlchemy / GORM / ... --> | |
| 数据库 | <!-- MySQL / PostgreSQL / SQLite / ... --> | |
| 认证 | <!-- JWT / Session / OAuth2 / 单用户简化 --> | |
| 部署 | <!-- Docker / 云服务器 / Vercel / ... --> | |

---

## 后端架构

<!-- 单后端项目只写一个，多后端项目逐一列出 -->

```
项目后端总览：

1. main-service（Spring Boot）
   - 职责：核心业务逻辑（CRUD、认证、业务编排）
   - 端口：8080
   - 调用关系：→ 调用 agent 获取 AI 结果

2. agent（FastAPI）
   - 职责：AI 推理、外部 API 封装
   - 端口：8000
   - 调用关系：被 main-service 调用
```

<!-- 架构决策规则（多后端时必填） -->
<!--
  模块归属规则：
  - AI 相关的端点 → agent
  - 其余业务逻辑 → main-service
  - 认证逻辑 → main-service
-->

---

## 项目约定

### 命名规范

<!-- 数据库表名、API 路径风格、变量命名等 -->

- 数据库：<!-- 下划线命名，如 user_roles -->
- API 路径：<!-- /api/xxx，RESTful 风格 -->
- 前端组件：<!-- PascalCase，单文件组件 -->

### 代码风格

<!-- 语言特定的格式化工具和规则 -->

- 后端：<!-- 遵循 Checkstyle / Prettier / Black / gofmt -->
- 前端：<!-- ESLint + Prettier，遵循 Vue/React 官方风格指南 -->

### Git 提交

<!-- 提交信息格式：feat / fix / docs / refactor / ... -->

---

## 常用命令

### 后端

```bash
# Spring Boot
./mvnw spring-boot:run          # 启动
./mvnw test                      # 测试

# FastAPI
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

### 前端

```bash
npm run dev       # 启动开发服务器
npm run build     # 生产构建
npm run lint      # 代码检查
```

### 数据库

```bash
# 初始化
mysql -u root -p < app/database/SqlInit.sql
```

---

## 外部依赖

<!-- 第三方 API、外部服务、环境变量等 -->

| 服务 | 用途 | 配置位置 |
|------|------|---------|
| <!-- 例：阿里云 OSS --> | <!-- 文件上传 --> | `application-secret.yml` |
| <!-- 例：OpenAI API --> | <!-- AI 推理 --> | `.env` |

---

## 已知问题 & 技术债务

<!-- 开发过程中记录，定期清理 -->

- [ ] <!-- 待解决 -->

---

## 变更记录

| 日期 | 变更内容 | 负责人 |
|------|---------|--------|
| <!-- YYYY-MM-DD --> | <!-- 初始创建 --> | |
