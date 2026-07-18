# AGENTS.md — AI 助手行为指引

本文档是所有 AI 编码助手（Claude Code、OpenCode、Cursor、Windsurf 等）在本项目中必须遵守的行为规则。

---

## 通用操作守则（铁律）

1. **文件优先用专用编程工具**：优先用平台内置 Read/Edit/Write 工具（默认 UTF-8 安全），通用 shell 处理文件内容是次要选择。
2. **PowerShell 5.1 默认 ANSI 会损坏 UTF-8 中文**：处理文件内容必须显式 `-Encoding UTF8` 或 `[System.IO.File]::ReadAllText/WriteAllText` + UTF8 编码；不确定就禁用，改用平台内置工具。
3. **批量改动先小样本验证**：改 1-2 个文件 → 立即校验（行数对、中文没乱）→ 通过才扩展。
4. **移动文件 = 复制 → 校验 → 删除 三步**：复制到目标 → 读一次校验完整 → 才删源；校验失败回滚（保源删目标）。
5. **破坏性改动前先备份**：复制到 `.bak` 或 `tmp/`，失败可回滚。
6. **改完立即自检**：读回来确认行数对、中文没乱、关键标记在；异常立即回滚或重做。

---

## 项目目录结构标准

所有 AI 助手在创建新文件、新模块时，必须遵守以下目录规范。**已有文件不强制迁移，新增文件必须按标准放置。**

### 核心原则（一句话）

> **根目录只留入口和配置，代码/测试/文档/工具各归其位。**

### 标准目录模板

#### 标准版（多模块项目）

```
project-root/
├── src/                    # 源代码（语言惯例用 lib/、app/、core/ 也可）
├── tests/                  # 测试代码
│   ├── unit/               #   单元测试
│   ├── integration/        #   集成测试（需要外部资源）
│   └── fixtures/           #   测试数据 / 样本 / mock 响应
├── docs/                   # 文档
│   ├── plans/              #   Boss 模式计划落盘
│   ├── architecture/       #   架构设计
│   └── CHANGELOG.md        #   变更日志
├── scripts/                # 构建 / 部署 / 运维脚本
├── tools/                  # 开发期工具（_check.py、_inspect.py 等）
├── data/                   # 运行期数据（★ gitignored）
│   ├── cache/
│   └── output/
├── config/                 # 配置文件
├── .gitignore
├── AGENTS.md               # AI 助手行为指引（本文件）
├── README.md
├── requirements.txt / package.json / go.mod  # 依赖声明
├── main.py / app.py                         # 主入口
└── Makefile / 启动.bat                      # 快捷启动
```

#### 最小化版（小项目 / 单文件项目）

```
project-root/
├── <name>.py / main.py      # 主文件
├── tests/
│   ├── fixtures/
│   └── test_<name>.py
├── docs/
├── scripts/
├── .gitignore
├── AGENTS.md
└── README.md
```

### 10 条目录铁律

1. **根目录只放**：入口文件、项目级配置（.gitignore、AGENTS.md、README.md）、依赖声明、快捷启动脚本
2. **源代码**：统一在 `src/` 或 `lib/` 下，不准散落在根目录
3. **测试代码**：统一在 `tests/` 下，与源代码目录结构镜像
4. **测试数据**：统一在 `tests/fixtures/` 或 `tests/data/`，不混在测试代码文件中
5. **文档**：统一在 `docs/` 下，不散落在根目录
6. **开发工具**（_check.py、_inspect.py、_scan.py、_verify.py 等）：放在 `tools/`，不准放根目录
7. **构建/部署脚本**：放在 `scripts/`，不准放根目录（Dockerfile 也归入此类）
8. **配置文件**：`config/` 目录统一放，不散落根目录
9. **运行期生成的文件**（缓存、日志、输出、截图、临时文件）：放在 `data/` `output/` `tmp/` 等目录，必须在 .gitignore 中排除
10. **已有项目不强制重构**，但新增模块从创建第一天起就必须按标准放置

### AI 助手行为红线

- **不要猜**：不确定 API 参数、加密算法、语法时，先查文档/抓包取证
- **不要重复造轮子**：写新功能前先搜索项目内是否已有同功能函数
- **不要在根目录创建文件**：任何新文件必须先确定所属目录
- **不要破坏已有代码**：只改你被要求改的部分
- **每次交付前自检**：改了什么、过没过测试、目录放对没