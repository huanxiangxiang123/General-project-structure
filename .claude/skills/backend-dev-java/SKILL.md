---
name: backend-dev-java
description: Java Spring Boot 后端增量开发 — 以"一个 API 端点"为粒度逐步构建，技术栈 Spring Boot + MyBatis-Plus + MySQL，每步可测试可审查。
trigger:
  - 后端开发
  - 写接口
  - 写API
  - 后端增量
  - 构建后端
  - 后端功能
  - 后端代码
dependency: tech-lead（需要先有 docs/specs/ 和开发计划）
---

# Java Spring Boot 后端增量开发 Skill

适用技术栈：**Spring Boot + MyBatis-Plus + MySQL**。以**一个 API 端点**为粒度逐步构建后端。

> **公共工程规范**：日志、注释、硬编码、面向维护等通用纪律见 [backend-dev-standards.md](../standards/backend-dev-standards.md)。本文件只包含 Spring Boot 技术栈特定内容。

---

## 前置条件

- `docs/specs/DataModel.md` — 实体定义
- `docs/specs/APIDesign.md` — 端点列表 + 请求/响应示例
- `docs/specs/ModuleDesign.md` — 模块职责与依赖
- `docs/milestones/DevelopmentPlan.md` — 里程碑与开发顺序
- `CLAUDE.md` — 技术栈已确认
- `app/frontend/` — 前端项目就绪
- `app/backend/` — 后端脚手架就绪
- 数据库已安装并可连接

> **TDD 铁律**：NO CODE WITHOUT A FAILING TEST FIRST。完整规则见 [backend-dev-standards.md](../standards/backend-dev-standards.md#tdd-铁律)。

---

## Step 0：基础环境准备（仅首次执行一次）

### 0.1 确认技术栈

从 `CLAUDE.md` 读取。本技能预期技术栈：

| 维度 | 标准选型 |
|------|---------|
| 语言 & 框架 | **Spring Boot 3.x** + JDK 17+ |
| ORM | **MyBatis-Plus**（`mybatis-plus-boot-starter`） |
| 数据库 | **MySQL** |
| 认证 | 从 CLAUDE.md 或 APIDesign.md 确认（JWT / Session / 单用户简化） |

> 如项目实际依赖与 CLAUDE.md 不一致，先与用户确认。

### 0.2 清理配置

- 注释掉当前阶段不需要的依赖和配置
- 保留核心依赖（`pom.xml`）：
  - `spring-boot-starter-web`
  - `mybatis-plus-boot-starter`
  - `mysql-connector-j`
  - `spring-boot-starter-validation`
  - `lombok`
  - `spring-boot-starter-test`
- **禁止**同时引入普通 `mybatis-spring-boot-starter`——MyBatis-Plus 已包含 MyBatis 核心

### 0.3 建立分层结构

```
backend/src/main/java/<base-package>/
├── common/          # 统一响应封装、全局异常处理、工具类
│   ├── enums/       # 枚举类
│   └── constant/    # 常量
├── config/          # 框架配置（MyBatis-Plus 分页插件、跨域、拦截器等）
├── entity/          # 数据库实体（MyBatis-Plus @TableName @TableId）
├── mapper/          # Mapper 接口（继承 BaseMapper<T>）
├── service/
│   └── impl/        # 业务逻辑实现
├── controller/      # 接口控制器
└── dto/             # 请求/响应传输对象

backend/src/main/resources/
├── mapper/          # ★ Mapper XML 映射文件
│   └── UserMapper.xml
├── application.yml
└── application-secret.yml
```

### 0.4 写入公共基础设施

- **统一响应格式** — `{ code, message, data }`
- **全局异常处理** — `@Slf4j` 修饰，区分业务异常（`log.warn`）和系统异常（`log.error`）
- **跨域配置** — 前端开发阶段必需
- **MyBatis-Plus 配置类** — 至少注入分页插件（`PaginationInnerInterceptor`）
- **日志配置** — SLF4J + Logback（Spring Boot 默认），控制台彩色 + 文件按天滚动保留 30 天

### 0.5 验证骨架

- 启动项目，确认无报错
- 访问 health check，确认服务可达

---

## Step 1~N：逐个端点实现

### 1. 确定 API 契约

从 `docs/specs/APIDesign.md` 读取当前端点的契约，结合前端代码验证。APIDesign.md 是概要设计，实现时可根据前端实际需要微调参数和字段，调整后回写。

### 2. 实现流程（TDD 驱动，自底向上）

```
① RED：写失败的测试
   写 Controller 集成测试或 Service 单元测试，验证端点的预期行为
   @WebMvcTest 或 @SpringBootTest 写测试 → 运行确认失败（不是语法错误）
      ↓
② 数据模型定义（如有新表 → DDL + Entity）
      ↓
③ 数据访问层（Mapper 接口 + Mapper XML）
      ↓
④ 业务逻辑层（Service 接口 + 实现）
      ↓
⑤ 接口层（Controller）
      ↓
⑥ GREEN：运行测试 → 确认全部通过
      ↓
⑦ curl 复核：用 curl 端到端验证（真实 HTTP 调用）
      ↓
⑧ REFACTOR：清理代码，保持测试绿色
      ↓
⑨ 前端对接：死数据替换为真实 API 调用
```

### 3. 各层 Spring Boot 规范

#### ① 数据模型

- 表名/字段名：数据库下划线 ↔ 代码驼峰
- 必须包含主键，建议包含 `created_at`、`updated_at`
- **Entity 类**：
  - `@TableName("users")` — 表映射
  - `@TableId(type = IdType.AUTO)` — 主键自增
  - `@TableField("avatar_url")` — 非自解释字段映射（驼峰自动映射时不需要）

#### ② 数据访问层

**Mapper 接口**（`mapper/XxxMapper.java`）：

```java
@Mapper
public interface UserMapper extends BaseMapper<User> {
    // 单表 CRUD 使用 BaseMapper 内置方法
    // 只声明自定义查询（多表关联、复杂条件）
    User findByUsername(@Param("username") String username);
}
```

- 必须继承 `BaseMapper<Entity>`，**禁止手写简单单表 SQL**
- 参数绑定使用 `#{}`，杜绝 SQL 注入

**Mapper XML**（`resources/mapper/XxxMapper.xml`）：

- `namespace` 指向 Mapper 接口全限定名
- `<resultMap>` 显式定义字段映射
- `<sql id="Base_Column_List">` 复用字段列表
- **禁止在注解中写 SQL**（`@Select`、`@Insert`），所有 SQL 统一在 XML 中管理

**MyBatis-Plus 配置**（`application.yml`）：

```yaml
mybatis-plus:
  mapper-locations: classpath:mapper/*.xml
  type-aliases-package: {{basePackage}}.entity
  configuration:
    map-underscore-to-camel-case: true
    log-impl: org.apache.ibatis.logging.slf4j.Slf4jImpl  # SQL 日志走 SLF4J
  global-config:
    db-config:
      id-type: auto
```

- **禁止**使用 `StdOutImpl`（绕过 SLF4J，日志不入文件）

#### ③ 业务逻辑层

- 接口与实现分离（`XxxService` + `XxxServiceImpl`）
- `@Slf4j` 修饰所有 Service 实现类
- 方法顺序：参数校验 → 业务处理 → 调用数据层 → 组装返回
- 异常统一抛出自定义异常，由全局异常处理器接管
- 日志级别：`log.info`（核心操作成功）、`log.warn`（业务异常）、`log.error`（需人工介入）、`log.debug`（开发调试）

#### ④ 接口层

- `@Slf4j` 修饰每个 Controller 类
- 仅做：接收参数 → 调 Service → 返回统一响应
- Controller 层**不** catch-log（异常由全局处理器统一记录，避免重复）

---

## 前端对接：死数据替换为真实接口

每完成一个后端端点并验证通过后，将前端对应功能从写死数据切换为真实 API 调用。

### 替换流程

1. **定位死数据** — 搜索 `ref([...])`、`reactive({...})`、`localStorage.getItem/setItem` 等
2. **封装 API 调用** — 在 `app/frontend/src/api/` 下按模块创建 API 封装文件
3. **替换死数据** — 三种状态（loading / error / empty），操作成功后重新拉取列表
4. **端到端验证** — 浏览器中走完整操作链路

| 死数据模式 | 替换方式 |
|-----------|---------|
| `const plans = ref([{id:1,...}])` | `const plans = ref([]); onMounted(async () => { plans.value = await getPlans() })` |
| `const user = reactive({name:'...'})` | `const user = ref(null); onMounted(async () => { user.value = await getUserInfo() })` |
| `localStorage.setItem('token','xxx')` | 登录成功从 API 响应获取真实 token |
| 组件内直接修改数组 | 先调 API 创建，成功后重新拉取列表 |

> 详见 [backend-dev-standards.md](../standards/backend-dev-standards.md) 的「前后端对齐」和「进度追踪」。
