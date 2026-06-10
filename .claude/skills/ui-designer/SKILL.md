---
name: ui-designer
description: UI 设计师 — 生成"总体到局部"的分层设计提示词，供外部平台按顺序使用。
trigger:
  - UI设计
  - 界面设计
  - 视觉设计
  - 设计规范
  - style guide
  - 组件样式
  - 配色
  - 字体
  - 设计提示词
  - design prompt
dependency: project-manager（需要先有 LayoutOutline.md）
---

# UI 设计师 Skill

基于 project-manager 产出的布局讨论，生成**分层递进**的 UI 设计提示词。产出写入 `design/style-guide/DesignPrompts.md`。

## 核心原则：总体到局部

提示词不是平行的——它们是一条**漏斗式流水线**：

```
Layer 1: 设计系统     →   建立全局视觉基调
        ↓ 基于已建立的风格
Layer 2: 逐页设计     →   将风格应用到每个页面
        ↓ 基于已确立的页面
Layer 3: 关键组件     →   在页面上下文中细化组件
```

**每层提示词都依赖上一层的产出，不重复描述已建立的风格。** 用户按 L1 → L2 → L3 顺序投喂给设计工具，每次只传入一条提示词，累积构建。

---

## 前置条件

确认以下文件存在后再启动：
- `docs/requirements/PRD.md`
- `design/style-guide/LayoutOutline.md`

如缺失，提示用户先运行 `/project-manager`。

---

## 工作流

### Step 1：收集设计偏好（5 个问题以内）

1. **风格参考** — 有没有欣赏的产品？（Linear / Notion / Airbnb / Stripe / Apple）
2. **色彩倾向** — 冷色/暖色？有无品牌色？亮色/暗色主题？
3. **密度偏好** — 紧凑型（高信息密度）还是舒展型（大留白）？
4. **字体气质** — 现代几何感还是传统人文感？
5. **目标平台** — 提示词给哪个工具用？（v0 / Galileo / Figma AI / 人类设计师）

### Step 2：分层撰写提示词

---

#### Layer 1：设计系统全局提示词

**目标**：让设计工具建立一个可复用的视觉系统。这是地基，后续所有提示词都基于它。

**撰写要点**：
- 只描述风格基调，不涉及任何具体页面或组件
- 足够具体让工具锁定方向，足够抽象让工具自由发挥
- 长度控制在 200-400 字

```
【Layer 1 — 传给设计工具，建立全局视觉系统】

Design a UI design system for a {应用类型}. Target users: {用户画像}.

Style: {3-5 个关键词}
Color mood: {整体色调氛围，如"cool blue-dominant with warm gray neutrals"}
Typography mood: {字体气质方向，如"modern geometric sans-serif, titles bold and punchy, body text clean and readable"}
Density: {留白策略，如"spacious and airy, generous padding, content breathes"}
Reference: {参考产品}

Foundations to define:
- A color palette with primary, secondary, accent, neutral grays, and semantic colors
- A type scale from caption to h1
- A spacing scale based on 4px or 8px grid
- Border radius and shadow tokens
- An icon style (line/fill/duotone, stroke weight, corner style)

Do NOT design any specific page yet — only output the design system foundations.
```

> 用户将此提示词投喂给设计工具，工具输出一套基础视觉系统。用户确认后进入 Layer 2。

---

#### Layer 2：逐页设计提示词

**目标**：在 Layer 1 建立的视觉系统基础上，逐个页面应用风格。

**撰写要点**：
- 开头引用"use the design system established in the previous step"
- 只描述该页面的独特内容，不重复色彩/字体/间距
- 聚焦于：页面结构 → 内容层级 → 视觉重点
- 每个页面提示词长度控制在 150-300 字

```
【Layer 2 — 传给设计工具，生成 {页面名称} 页面】

Using the design system from the previous step, design the {页面名称} page.

Page type: {列表页/详情页/表单页/仪表盘/登录页}
Layout structure (from LayoutOutline):
{从 LayoutOutline 提取的该页区域划分}

Content & hierarchy:
- {顶部区域有什么，视觉权重}
- {主体区域的内容排列和优先级}
- {侧边/底部区域的内容}

Visual emphasis: {这一页用户最需要看到/操作什么}

Include handling for: empty state, loading state.
```

> 逐个投喂，每页一条。当某页面需要突出的组件（如复杂表格、特殊图表）时，标记为"待 Layer 3 细化"，不在本层展开。

---

#### Layer 3：关键组件提示词

**目标**：在 Layer 2 已确立的页面上下文中，细化具体组件。

**撰写要点**：
- 仅对 Layer 2 中标记的复杂组件使用，不需要覆盖所有基础组件
- 开头引用所在页面："On the {页面名称} page designed in the previous step..."
- 聚焦于该组件的状态变化和交互细节
- 长度控制在 100-200 字

```
【Layer 3 — 传给设计工具，细化 {组件名称} 组件】

On the {所在页面} designed in the previous step, refine the {组件名称} component.

Variants needed: {default / hover / active / disabled / loading / error}
Placement: {在页面中的具体位置}

Details:
- States: {各状态间的视觉变化逻辑，如"hover slightly darkens the background, active scales to 97%"}
- Transitions: {动效描述，如"state changes crossfade over 200ms ease"}
- Edge cases: {极端内容时的处理，如 very long text → ellipsis}
```

> 只对需要精细控制的组件使用 Layer 3。基础组件（普通按钮、输入框）由 Layer 2 的页面提示词自然覆盖，无需单独细化。

---

## 产出

### `design/style-guide/DesignPrompts.md`

```markdown
# Design Prompts — {项目名称}

> 使用方式：按 L1 → L2 → L3 顺序投喂给设计工具。每条独立复制，逐条迭代。

---

## L1: Design System
（Layer 1 提示词原文）

---

## L2: Pages

### {页面名称}
（Layer 2 提示词原文）

### {页面名称}
...

---

## L3: Key Components

### {组件名称}
> 所在页面：{页面名称}
（Layer 3 提示词原文）

### {组件名称}
...
```

---

## 撰写原则

- **分层递进，不重复**。L2 不重述 L1 的色彩/字体，L3 不重述 L2 的页面结构。每层只说本层新增的信息。
- **自然语言，不数值化**。说"large border radius"而非"12px"，说"subtle shadow"而非"0 2px 8px rgba(0,0,0,0.08)"。
- **短小聚焦**。L1 ≤ 400 字，L2 每条 ≤ 300 字，L3 每条 ≤ 200 字。越往下越短。
- **描述意图**。说"make the primary action button visually dominant"而非"button is blue and 48px tall"。
- **适配目标平台**。如果目标工具是英文（v0、Midjourney），提示词正文用英文；中文工具或人类设计师用中文。

---

## 执行纪律

- Step 1 收集偏好前禁止开始写提示词。
- 每写满一层暂停，让用户确认后再进入下一层。
- L1 必须最先确认——后续所有层都依赖它，改 L1 等于全改。
- L3 只覆盖确实需要细化的组件，不要求覆盖所有组件。
- 不涉及任何实现代码。
