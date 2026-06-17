---
name: backend-dev-python
description: Python FastAPI 后端增量开发 — 以"一个 API 端点"为粒度逐步构建，技术栈 FastAPI + Pydantic + httpx，每步可测试可审查。适用于 AI Agent 服务、微服务、独立 Python 后端等场景。
trigger:
  - Python 后端开发
  - FastAPI 开发
  - 写 Python 接口
  - Python API
  - Agent 端点
  - FastAPI 端点
  - Python 增量开发
dependency: tech-lead（需要先有 docs/specs/ 和开发计划）
---

# Python FastAPI 后端增量开发 Skill

适用技术栈：**FastAPI + Pydantic + httpx**。以**一个 API 端点**为粒度逐步构建后端。

> **公共工程规范**：日志、注释、硬编码、面向维护等通用纪律见 [backend-dev-standards.md](../standards/backend-dev-standards.md)。本文件只包含 Python / FastAPI 技术栈特定内容。

---

## 前置条件

- `docs/specs/DataModel.md` — 实体定义（如涉及数据库）
- `docs/specs/APIDesign.md` — 端点列表 + 请求/响应示例
- `docs/specs/ModuleDesign.md` — 模块职责与依赖
- `docs/milestones/DevelopmentPlan.md` — 里程碑与开发顺序
- `CLAUDE.md` — 技术栈已确认（含 Python/FastAPI 相关行）

> **TDD 铁律**：NO CODE WITHOUT A FAILING TEST FIRST。完整规则见 [backend-dev-standards.md](../standards/backend-dev-standards.md#tdd-铁律)。

---

## Step 0：基础环境准备（仅首次执行一次）

### 0.1 确认技术栈

从 `CLAUDE.md` 读取 Python 相关技术选型：

| 维度 | 标准选型 |
|------|---------|
| 语言 | **Python 3.10+** |
| Web 框架 | **FastAPI** |
| 数据校验 | **Pydantic v2** |
| HTTP 客户端 | **httpx**（异步）或 `requests`（同步） |
| ASGI 服务器 | **uvicorn** |
| 数据库 ORM | SQLAlchemy / SQLModel（按需，从 CLAUDE.md 确认） |

> 如项目实际依赖与 CLAUDE.md 不一致，先与用户确认。

### 0.2 建立虚拟环境

```bash
python -m venv .venv
source .venv/bin/activate   # Linux/macOS
# .venv\Scripts\activate    # Windows
pip install -r requirements.txt
```

`requirements.txt` 最小内容：

```
fastapi>=0.115.0
uvicorn[standard]>=0.32.0
httpx>=0.28.0
pydantic>=2.0.0
```

### 0.3 建立分层目录结构

从 `CLAUDE.md` 读取项目规定的后端目录。如未规定，使用以下默认结构：

```
<backend-dir>/
├── main.py              # 入口：创建 app，注册路由，配置中间件
├── config.py            # 配置：从环境变量读取
├── requirements.txt
├── models/              # Pydantic 数据模型
│   ├── __init__.py
│   ├── request.py       # 请求体模型
│   └── response.py      # 响应体模型
├── routers/             # API 路由处理器（对应 Controller 层）
│   ├── __init__.py
│   └── *.py
├── services/            # 业务逻辑（对应 Service 层）
│   ├── __init__.py
│   └── *.py
└── utils/               # 工具函数
    ├── __init__.py
    └── *.py
```

**分层职责**：

| 层 | 目录 | 职责 | 禁止 |
|----|------|------|------|
| 入口 | `main.py` | 创建 app、注册路由、异常处理器 | 不写业务逻辑 |
| 路由 | `routers/` | 接收参数 → 调 service → 返回响应 | 不写业务逻辑 |
| 业务 | `services/` | 核心逻辑、外部 API 调用、数据处理 | 不依赖 Request/Response 对象 |
| 模型 | `models/` | Pydantic 模型定义 | 不写逻辑代码 |
| 工具 | `utils/` | 纯函数工具 | 不依赖框架 |

### 0.4 写入公共基础设施

**main.py 最小骨架**：

```python
"""
<服务名> — <一句话描述>

启动: uvicorn main:app --host 0.0.0.0 --port <port>
"""

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import JSONResponse
import logging

# ── 日志配置 ──
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s [%(name)s] %(message)s",
    handlers=[logging.StreamHandler()],
)
logger = logging.getLogger(__name__)

# ── 创建 app ──
app = FastAPI(title="<服务名>", version="0.1.0")

# ── 全局异常处理 ──
@app.exception_handler(HTTPException)
async def http_exception_handler(request: Request, exc: HTTPException):
    logger.warning("HTTP异常 %s %s: %s", request.method, request.url.path, exc.detail)
    return JSONResponse(status_code=exc.status_code, content={"detail": exc.detail})

@app.exception_handler(Exception)
async def general_exception_handler(request: Request, exc: Exception):
    logger.error("未处理异常 %s %s", request.method, request.url.path, exc_info=exc)
    return JSONResponse(status_code=500, content={"detail": "内部服务错误"})

# ── 健康检查 ──
@app.get("/health")
async def health():
    return {"status": "ok"}

@app.get("/")
async def root():
    return {"service": "<服务名>", "version": "0.1.0", "status": "running"}
```

**config.py 模板**：

```python
"""应用配置（从环境变量读取）"""
import os

AI_API_URL = os.getenv("AI_API_URL", "https://api.openai.com/v1/chat/completions")
AI_API_KEY = os.getenv("AI_API_KEY", "")
AI_MODEL = os.getenv("AI_MODEL", "gpt-4o-mini")
AI_TIMEOUT = int(os.getenv("AI_TIMEOUT", "30"))
MAX_RESULTS = int(os.getenv("MAX_RESULTS", "10"))
LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
```

- 所有可变配置走环境变量，提供合理默认值
- 配置值在 `config.py` 集中读取，**禁止**在各模块散落 `os.getenv`

### 0.5 验证骨架

```bash
uvicorn main:app --host 0.0.0.0 --port 8000
curl http://localhost:8000/health  # → {"status":"ok"}
```

---

## Step 1~N：逐个端点实现

### 1. 确定 API 契约

从 `docs/specs/APIDesign.md` 读取契约，结合调用方代码验证。APIDesign.md 是概要设计，实现时可微调，调整后回写。

### 2. 实现流程（TDD 驱动，自底向上）

```
① RED：写失败的测试
   用 pytest + httpx 写端点集成测试 → 运行确认失败（不是语法错误）
   TestClient 或 httpx.AsyncClient 发送请求 → 断言状态码和响应体
      ↓
② Pydantic 模型（models/request.py + response.py）
      ↓
③ 业务逻辑层（services/）
      ↓
④ 路由层（routers/）
      ↓
⑤ 注册路由（main.py 中 include_router）
      ↓
⑥ GREEN：运行测试 → 确认全部通过
      ↓
⑦ curl 复核：用 curl 端到端验证（真实 HTTP 调用）
      ↓
⑧ REFACTOR：清理代码，保持测试绿色
```

### 3. 各层 FastAPI 规范

#### ① Pydantic 模型

```python
# models/request.py
from pydantic import BaseModel, Field

class CreateItemRequest(BaseModel):
    """创建项目的请求体"""
    title: str = Field(..., min_length=1, max_length=200, description="标题")
    priority: int = Field(default=0, ge=0, le=5, description="优先级 0-5")
    tags: list[str] = Field(default_factory=list, description="标签列表")
```

- 使用 Pydantic v2 `BaseModel`
- 每个字段用 `Field()` 添加校验和描述（会出现在 OpenAPI 文档中）
- 使用 Python 3.10+ 原生类型语法（`list[str]`、`str | None`，而非 `List[str]`、`Optional[str]`）
- 必须字段用 `Field(...)`，可选字段用 `Field(default=...)`
- 请求和响应分文件或至少分区清晰

#### ② 业务逻辑层

```python
# services/item_service.py
import logging

logger = logging.getLogger(__name__)


async def create_item(title: str, priority: int = 0) -> dict:
    """根据请求创建项目。

    Args:
        title: 标题。
        priority: 优先级 0-5。

    Returns:
        dict: 创建成功的项目信息。

    Raises:
        ValueError: 当标题重复时抛出。
    """
    logger.info("创建项目, title=%s, priority=%d", title, priority)

    # 业务逻辑 ...

    logger.info("项目创建成功, title=%s", title)
    return {"id": 1, "title": title}
```

- 纯函数或类，**不依赖** FastAPI 的 `Request`、`Response`、`HTTPException`
- 需要抛异常时，抛 Python 标准异常（`ValueError`、`RuntimeError`），由路由层转换为 HTTPException
- 每个公开函数 **docstring**（Google style：Args、Returns、Raises）
- 每个文件顶部 `logger = logging.getLogger(__name__)`

#### ③ 路由层

```python
# routers/items.py
import logging
from fastapi import APIRouter, HTTPException
from services import item_service

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/items", tags=["items"])


@router.post("", status_code=201)
async def create_item(request: CreateItemRequest):
    """创建新项目"""
    logger.info("收到创建项目请求, title=%s", request.title)
    try:
        result = await item_service.create_item(request.title, request.priority)
        logger.info("创建项目成功, title=%s", request.title)
        return result
    except ValueError as e:
        logger.warning("创建项目失败(业务校验不通过): %s", e)
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        logger.error("创建项目失败(系统错误): %s", e, exc_info=True)
        raise HTTPException(status_code=500, detail="创建失败，请稍后重试")
```

- 只做三件事：**收参数** → **调 service** → **返回响应**
- 不写业务逻辑——哪怕一行校验也不要
- 异常转换：`ValueError`/`KeyError` → 400；`PermissionError` → 403；其他 → 500
- 日志：请求入口 `info` + 业务失败 `warning` + 系统错误 `error`
- 使用 `response_model` 参数自动序列化和校验响应

#### ④ 注册路由

```python
# main.py（追加）
from routers import items
app.include_router(items.router)
```

#### ⑤ 手动验证

每个端点完成后，提供可直接复制运行的 curl 命令：

```bash
# 正常请求
curl -X POST http://localhost:8000/api/items \
  -H "Content-Type: application/json" \
  -d '{"title": "测试项目", "priority": 3}'

# 边界：空标题
curl -X POST http://localhost:8000/api/items \
  -H "Content-Type: application/json" \
  -d '{"title": "", "priority": 3}'
# → 422 Unprocessable Entity
```

---

## 通用编码规范（Python 特定）

### 类型注解

- 所有函数签名必须有完整的类型注解（参数 + 返回值）
- 使用 Python 3.10+ 原生语法：`list[str]`、`dict[str, int]`、`str | None`
- Pydantic 模型字段使用 `Field()` 标注
- `pyright` / `mypy` 检查应零错误

### 异步

- IO 密集型操作（HTTP 调用、数据库查询、文件读写）使用 `async/await`
- 计算密集型操作使用同步函数（避免阻塞事件循环）
- FastAPI 路由处理函数默认 `async def`

### 异常处理分层

```
services/     → 抛出 Python 标准异常（ValueError, RuntimeError, ...）
routers/      → try/except，转换为 HTTPException
main.py       → 全局 exception_handler 兜底
```

- services 层**不要** import `HTTPException`——保持框架无关
- routers 层负责"翻译"——标准异常 → HTTP 状态码
- main.py 全局处理器捕获所有漏网异常，返回 500

> 日志、注释、硬编码杜绝、面向维护等通用规范见 [backend-dev-standards.md](../standards/backend-dev-standards.md)。
