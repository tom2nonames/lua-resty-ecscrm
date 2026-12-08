# lua-resty-ecscrm 开发计划

> 基于 OpenResty 的 EC（亿客 CRM，open.workec.com）Open API v2 调用库
> 文档来源：https://open.workec.com/newdoc/doc/2UCZAFYjQr（及开放平台全部接口文档，2026-08 研读）

---

## 一、文档研读结论（M0 已完成）

### 1.1 协议要点

| 项 | 内容 |
| :--- | :--- |
| Base URL | `https://open.workec.com`，新版接口统一带 `/v2` 前缀（如 `/v2/customer/queryList`） |
| 数据格式 | HTTPS + JSON + UTF-8；文件上传接口除外（multipart/form-data） |
| 请求头 | `Content-Type: application/json`（文件上传除外）、`X-Ec-Cid`（企业ID）、`X-Ec-TimeStamp`（毫秒时间戳）、`X-Ec-Sign` 或 `X-Ec-Third-Token` |
| 加密传输 | 可选 `X-Ec-Encryption-Type: AES`（仅手机查重、新增客户、录入线索），AES-128-ECB/PKCS5Padding + Base64，密钥向官方申请 |
| 签名有效期 | 120 秒（超时需重新签名） |
| 响应包 | `{"code":200,"msg":"成功","data":{...}}`，`code=200` 为成功 |

**认证方式（3 种）**

1. **标准签名**：`X-Ec-Sign = upper(md5("appId="..appId.."&appSecret="..appSecret.."&timeStamp="..ms))`，参数名区分大小写、顺序不可变。
2. **第三方 Token 签名**：同上，但用 `token` 替换 `appSecret`（不暴露密钥、可限权）。
3. **直接 Token 认证**：`X-Ec-Third-Token` 替代签名头，无需计算签名（适合单向推送场景）。

**限流规则**：单企业 1 分钟 300 次；单接口每天 50000 次；单企业每天 200000 次。
HTTP 429 表示网关拒绝；业务码 1010（总次数超限）、1011（接口超限）、1012（分钟超限）、1013（3 秒内重复参数）。

**常见业务码**：200 成功 / 500 系统错误 / 501 超时 / 1001 繁忙 / 1002 未开通 / 1003 IP 不合法 / 1004 认证失败 / 1005 企业ID错 / 1006 签名错 / 1007 套餐过期 / 1008 签名过期 / 10002-10008 参数类错误 / 1013 接口权限未开通。

**主动推送（回调）**：EC 数据变更后 POST 到企业配置的 pushUrl，携带 `X-Ec-Cid`、`X-Ec-TimeStamp`、`X-Ec-Sign`（MD5 旧版）、`Ec-Access-Sign`（SHA256 新版推荐）、`Ec-Access-Time`；接收方需 **5 秒内返回 HTTP 200**（不是 JSON 里的 200），否则记为推送失败且不重试。推送类型：客户维度 1~33、binlog 维度 200~203（203 为 AI 外呼，`talkInfo` 对话记录单条可 >10KB）、用户维度 500~511。

**查询主动推送**（用户指定文档 2UCZAFYjQr）：`POST /v2/apipush/getApiPush`，入参 `beginTime`/`endTime`（格式 `yyyy-MM-dd HH:mm:ss`，必填）、`pageSize`（默认/上限 1000）、`onlyError`（默认 true）。无分页、只能查最近半年、数据多需按时间段拆查。

### 1.2 API 全貌（约 140 个接口，16+ 业务域）

| 域 | 接口数 | 代表接口 |
| :--- | :--- | :--- |
| 1. 客户修改&创建 | 9 | 新增客户、修改/批量修改、合并、文件上传、共享、放弃、变更跟进人、修改阶段 |
| 2. 客户查询 | 12 | 列表查询(queryList)、批量查询、手机查重、AES 查重、导出、头像、标签、分组、文件 |
| 3. 统一查询 | 4 | 销售计划×3、客户进展统计、订单数统计 |
| 4. 沟通记录&轨迹 | 10 | 轨迹分页、电话外呼、空闲用户、跟进记录（批量添加/导出）、电话记录（添加/导出/录音）、外呼记录上传 |
| 5. 架构和权限 | 16 | 部门×4、用户×6、角色×6 |
| 6. 异步任务 | 2 | 创建任务、查询任务（导出类接口的异步模式） |
| 7. 配置相关 | 7 | 客户自定义字段、字段分组、业务组、来源、客户进展、级联字段 |
| 8. 统计相关 | 12 | 电话/效率/标签/客户数量 数字图与图表 |
| 9. 销售计划 | 1 | 销售计划模板 |
| 10. 订单&产品 | 29 | 订单 CRUD、回款/回款计划、产品、附件、退货、状态 |
| 11. 客户标签 | 5 | 标签/标签分组管理 |
| 12. 企业联系人 | 5 | 增删改查 |
| 13. 推送通知 | 2 | 第三方发送通知、查询主动推送 |
| 14. 汇营销（线索） | 3 | 录入线索、线索自定义字段 |
| 15. 新版待办及任务 | 24 | 待办 8 / 电话任务 9 / 周期规则 9（0.5.x 已实现，模块 client.todo / client.task_rule） |
| 16. EC 企业微信版 | 2 | 自建应用、加微信任务 |
| 17. AI 相关 | 2 | 沟通数据上传分析、查询分析 |

---

## 二、项目目标

1. 在 OpenResty 下以 **cosocket 非阻塞**方式调用 EC Open API v2 的 Lua 库，不阻塞 worker。
2. 统一请求层：签名/认证（3 种模式）、AES 加密传输、客户端限流守卫、重试、响应解析与错误模型。
3. 按业务域封装的接口模块（薄封装，参数原样透传 + 校验）。
4. **主动推送接收端**：验签（MD5 + SHA256）、5 秒内应答、按 type 分发、含 AI 外呼大 Body 处理。
5. 符合 lua-resty 社区规范：rockspec、busted 单元/契约测试、**Test::Nginx 集成测试**、文档、nginx 示例、CI。

## 三、技术选型

| 项 | 选择 | 说明 |
| :--- | :--- | :--- |
| 运行时 | OpenResty ≥ 1.19（LuaJIT） | cosocket 非阻塞 HTTP |
| HTTP 客户端 | `lua-resty-http` 0.17.x | 注入式设计，测试时可用 mock 替换 |
| 加密/摘要 | `lua-resty-string` | md5、AES-128-ECB、base64 |
| 限流 | `shared dict` 自研计数器（或 lua-resty-limit-traffic） | 分钟/天两级 + 3 秒去重 |
| 测试（单元/契约） | busted + resty-cli | 单元测试 + mock HTTP 契约测试 |
| 测试（集成） | Test::Nginx（Test::Nginx::Socket） | `prove t/`，真实 OpenResty + mock EC 上游 |
| 打包 | luarocks rockspec | 命名 `lua-resty-ecscrm` |
| 命名空间 | `resty.ecscrm.*` | 符合 OpenResty 生态惯例 |

## 四、目录结构

```
lua-resty-ecscrm/
├── lib/resty/ecscrm/
│   ├── init.lua          # 主入口：配置、client 构造、模块装载
│   ├── request.lua       # 请求层：签名/认证头/重试/限流/AES
│   ├── response.lua      # 响应解析 + 错误类型（EcError）
│   ├── sign.lua          # 签名算法（MD5）
│   ├── crypto.lua        # AES-128-ECB/PKCS5 + Base64
│   ├── rate_limit.lua    # 客户端限流守卫（shared dict）
│   ├── errors.lua        # 错误码表与分类（可重试/限流/参数）
│   ├── enums.lua         # 枚举常量（callType、pushType、轨迹类型等）
│   ├── util.lua          # 时间格式化、分页/排序/时间区间参数构造
│   ├── customer.lua      # 客户域
│   ├── track.lua         # 沟通记录&轨迹&电话域
│   ├── order.lua         # 订单&产品域
│   ├── org.lua           # 架构/角色/用户/部门
│   ├── config.lua        # 配置类查询
│   ├── stat.lua          # 统计
│   ├── tag.lua           # 客户标签
│   ├── contact.lua       # 企业联系人
│   ├── lead.lua          # 线索（汇营销）
│   ├── task.lua          # 异步任务（create→poll→fetch）
│   ├── push.lua          # 第三方发送通知 / 查询主动推送
│   ├── callback.lua      # 推送接收端：验签 + type 分发 + handler 注册
│   └── ai.lua            # AI 相关
├── spec/                 # busted 单元/契约测试（按模块组织）
├── t/                    # Test::Nginx 集成测试（真实 OpenResty + mock EC 上游）
│   ├── 01-sign.t         # 签名与请求头真实性
│   ├── 02-retry.t        # 429/1001/1008 重试行为
│   ├── 03-rate-limit.t   # 客户端限流守卫
│   ├── 04-aes.t          # AES 加密链路（上游解密校验）
│   ├── 05-callback.t     # 推送接收端验签/分发/5 秒应答
│   └── 06-upload.t       # 文件上传（multipart）
├── examples/             # nginx.conf 示例、快速上手 main.lua
├── docs/
│   ├── api-map.md        # docId → endpoint → 入参/出参 映射表（全量接口契约）
│   └── push-types.md     # 主动推送类型与 data 结构
├── lua-resty-ecscrm-0.1.0-1.rockspec
├── PLAN.md
├── README.md
└── LICENSE
```

## 五、核心设计要点

### 5.1 统一请求层（request.lua）
- `_request(method, path, params, opts)` 统一入口：生成毫秒时间戳 → 签名/认证头 → 可选 AES 加密 body → cosocket 发送 → 响应解析。
- 每个业务模块均为薄封装：`customer.addCustomer(params)` → `_request("POST", "/v2/customer/addCustomer", params)`。
- 头注入点支持自定义（后续扩展）。

### 5.2 错误模型（response.lua / errors.lua）
- `EcError { code, msg, http_status, retryable, rate_limited, err_type }`。
- `err_type` 分类：`auth`（1002~1008）、`rate_limit`（1010~1013 / 429）、`param`（10002~10008）、`business`（其余业务码）、`network`（超时/连接失败）。
- 业务码表、限流码表、电话外呼子码表从官方文档提取进 `errors.lua`。

### 5.3 重试策略（可配置，默认关闭）
- 自动重试：429、1001（繁忙）、1012（分钟限流）→ 指数退避，最多 3 次。
- 1008（签名过期）→ 重签后重发 1 次。
- 幂等标记：写接口默认不重试（`opts.retry` 显式开启）；查接口默认开。

### 5.4 客户端限流守卫（rate_limit.lua）
- shared dict 两级计数：企业级 300/min、200000/day；接口级 50000/day。
- 3 秒内相同参数请求直接丢弃（对应官方 1013），可开关。
- 命中本地限流时返回 `rate_limited` 错误而非打到线上。

### 5.5 AES 加密模式（crypto.lua）
- `X-Ec-Encryption-Type: AES` + body 整体 AES-128-ECB/PKCS5Padding 加密 + Base64。
- 密钥通过配置注入，仅手机查重、新增客户、录入线索三个接口启用。
- **文档自带测试向量**：key=`cbfc354f946317573f50d08a93123dfb`，明文 `{"mobile":"18230520000"}` → 密文 `ZBDv3pgDEOWBmZKjP4yGoDkPkYLd1VnSnJC7Rfd4LLw=`（可用作单测）。

### 5.6 异步任务模式（task.lua）
- 导出/大批量类接口走「创建任务 → 轮询查询任务 → 获取结果」。
- 封装 `run_task(create_fn, poll_opts)`：自动轮询（间隔/超时可配）、结果类型归一化。

### 5.7 文件上传
- 客户-文件上传、订单附件等：multipart/form-data（lua-resty-http 构造 body），独立里程碑验证。

### 5.8 推送接收端（callback.lua）
- 验签：旧版 `X-Ec-Sign`（MD5，算法同调用侧）；新版 `Ec-Access-Sign`（SHA256）优先。
- 时间戳时效校验（默认 ±30 秒，可配）。
- 5 秒内返回 HTTP 200；handler 注册表按 `type` 分发（含 203 大 Body 解析、用户维度 500~511 无 crmId 结构差异）。
- 配套 `push.queryApiPush()`（用户指定文档接口）查询失败推送。

### 5.9 安全
- 日志脱敏：不打印 appSecret/AES 密钥/签名原文。
- 密钥来源支持从环境/配置注入，不硬编码。

## 六、里程碑（M0~M9 共 10 个迭代）

| 里程碑 | 内容 | 交付物 | 验收标准 |
| :--- | :--- | :--- | :--- |
| **M0** 文档调研 | 协议提取、API 清单 | `docs/api-map.md`（docId→endpoint→参数 全量映射） | ✅ 已完成 |
| **M1** 脚手架+核心 | 目录/rockspec/CI；sign、request、response；**Test::Nginx 测试基座**（t/ 拉起真实 OpenResty + mock 上游） | 核心请求层 + 单测 + 集成测试基座 | ✅ 签名向量/响应解析/首个 Test::Nginx 用例通过 |
| **M2** 健壮性 | 3 种认证、重试、限流守卫、AES | 全套基础能力 | ✅ 文档 AES 向量/限流/重试/AES 集成测试通过 |
| **M3** 客户域（优先） | 新增/修改/批量/合并/放弃/阶段/列表/详情/查重/导出/标签/文件 | customer.lua | ✅ 17 接口契约 + 集成测试通过（含 multipart 上传） |
| **M4** 企业联系人域（优先） | 新增/删除/更新/查询/联系人其他接口 | contact.lua | ✅ 4 接口契约测试通过 |
| **M5** 沟通域 | 轨迹/跟进/电话记录/外呼/录音/导出 + 异步任务落地 | track.lua、task.lua | ✅ 契约测试 + wait_task 轮询/超时/失败覆盖 |
| **M6** 推送接收 | 验签/分发/查询主动推送 | callback.lua、push.lua | ✅ 端到端 200/403/500 + 大 body 文件回退 |
| **M7** 其余域 | 组织/配置/统计/标签/线索/AI | org/config/stat/tag/lead/ai | ✅ 51 接口契约测试通过（配置域挂 `client.cfg`） |
| **M8** 订单&产品域（0.2.0） | 订单 CRUD/回款/回款计划/产品/附件/退货 | order.lua | ✅ 30 端点契约 + 集成测试通过；4 个富文本接口 URL 已从官方文档找回（updateStatus/getSales/getSalesDetail/getSalesFieldMapping） |
| **M9** 文档+发布 | README、nginx 示例、CI、打 tag | 发布 0.1.0（客户/企业联系人/沟通/推送） | ✅ README/示例/demo 完成；91 单元 + 26 集成全绿（0.2.0 后 95 单元 + 30 集成） |
| **0.3.0** 自定义字段适配 | fields.lua 适配器 + 读接口自动接入 | 自定义字段富记录/定义缓存/级联名称 | ✅ 121 单元 + 34 集成全绿（0.3.0） |
| **0.4.0** 字段键映射 | config.field_key_loader 自定义函数按频率拉取键映射并缓存 | field_key 业务键转换 + 业务键索引 | ✅ 129 单元 + 34 集成全绿（0.4.0） |
| **0.5.0** 多租户+真环境冒烟 | tenant.lua 租户管理、conf/tenants（gitignore）、smoke.lua | 按名称/类型取客户端、真环境验证 | ✅ 138 单元 + 34 集成全绿；真环境 2/4 租户连通（2 家待加 IP 白名单） |
| **0.5.x 补全** 接口补全 + 推送文档 | 补 17 个接口（客户 4：share/face/delcrms/getCrmVisitDetails；组织 4：user delete/recover/update/findUserInfoById；标签 2：addLabel/addLabelGroup；轨迹 3：find*/save；推送 1：push/customer；销售计划 1：getPlanTemplate；企微 2：selfbuilt/addwechat）；新增 `docs/push-types.md`；响应层兼容 `errCode/errMsg` 包裹 | 接口覆盖 148/148（含待办 8 / 任务 9 / 规则 9） | ✅ 146 单元 + 34 集成全绿 |

**工时粗估**：M1~M2（基础能力）约 2~3 天；M3~M4（优先域）约 2~3 天；M5~M7 约 3~4 天；M9 约 1 天。**0.1.0（不含订单域）约 8~12 人日**；订单域（M8）后续约 2~3 人日（0.2.0，不含真环境联调）。

## 七、测试策略（三层）

1. **单元测试**（busted + resty-cli）：
   - 签名算法：对照文档 php/python 示例的已知结果。
   - AES 加解密：文档密钥+密文向量。
   - 响应解析/错误分类：全量错误码表。
   - 限流计数器：模拟时间窗。
2. **契约测试**（busted，注入 mock http 客户端）：用文档中的请求/响应示例 JSON 回放，验证：请求头（签名/时间戳/Cid）、body 序列化、响应解析。每个接口一个 spec。
3. **集成测试（Test::Nginx）**：`prove t/` + Test::Nginx::Socket 拉起**真实 OpenResty 实例**，库在真实 cosocket 环境运行；上游为本地 mock EC 服务（同 nginx 内 stub location 回放文档示例）。覆盖：
   - 真实发出的 HTTP 请求头正确（`X-Ec-Cid` / `X-Ec-TimeStamp` / `X-Ec-Sign` 大小写与算法）；
   - 重试行为：上游返回 429 / 1001 / 1008，断言重试次数与退避；
   - 客户端限流守卫在真实请求流下生效（300/min 阈值）；
   - AES 加密链路：上游用文档密钥解密校验 body；
   - 推送接收端端到端：构造签名 payload POST 到回调 location，断言验签、按 type 分发、5 秒内返回 200、失败记录可经 `getApiPush` 查询；
   - 文件上传 multipart 的真实性校验。
4. **真环境冒烟**（可选，需要真实 corpId/appId/appSecret）：在开发/测试企业跑只读接口（列表查询、配置查询）。
5. **CI**：GitHub Actions（OpenResty 镜像 + `luarocks install busted` + `cpanm Test::Nginx::Socket`），并行跑 `busted spec/` 与 `prove t/`。

## 八、风险与对策

| 风险 | 影响 | 对策 |
| :--- | :--- | :--- |
| 文档与线上行为不一致 | 接口调用失败 | 契约测试用文档示例；真环境冒烟；遇到差异回写 api-map.md |
| 接口数量大（~140） | 周期长 | 分域迭代，**客户/企业联系人优先**，订单域后续补齐 |
| Test::Nginx 环境依赖（perl/prove、真实 nginx 进程） | CI 复杂度上升 | CI 镜像预装依赖；本地 `make test` 一键跑全部测试 |
| 限流 | 线上被限 | 客户端守卫 + 批量接口优先（官方建议） |
| 文件上传/异步导出格式差异 | M5 风险 | 独立集成测试步骤，不阻塞主流程 |
| 新版待办/任务文档存在 newTask/task 两版路径 | 调用路径选错 | 统一用文档「接口信息」中的 `/v2/newTask/*`；旧版 `/v2/task/*`（query 需 userType）未封装 |
| 订单域延后实现 | 文档可能变动 | M8 开工前重新拉取文档核对 api-map |
| 签名/时间戳细节（毫秒、大小写） | 全部调用失败 | 单测 + Test::Nginx 真实请求头断言覆盖 |

## 九、待确认决策（开工前）

> ✅ 已确认：**接口覆盖范围 = 客户域 + 企业联系人优先（0.1.0），订单&产品域后续补齐（0.2.0）**；**测试体系 = busted 单元/契约测试 + Test::Nginx 集成测试**。

> ✅ 已确认（开工定案）：① 认证方式 **3 种全支持**（标准签名 / 第三方 Token 签名 / 直接 Token）；② **推送接收端纳入 0.1.0**（与「查询主动推送」配套闭环）；③ OpenResty 基线 **≥ 1.19（LuaJIT 2.1）**；④ HTTP 客户端 **固定 `lua-resty-http` 0.17.x**（通过注入层保留可替换性）。

1. **认证方式范围**：建议 3 种全支持（标准签名/第三方 Token 签名/直接 Token），成本低、覆盖全场景。
2. **推送接收端**：建议纳入（与「查询主动推送」配套，形成闭环）；若暂不需要可延后到 0.2。
3. **OpenResty 版本基线**：建议 ≥ 1.19（LuaJIT 2.1），与生产环境确认。
4. **HTTP 客户端**：固定 `lua-resty-http` 0.17.x（行为稳定），或允许通过注入层兼容其他实现。
