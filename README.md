# 中小型商超进销存管理系统

> 本科毕业设计项目：《基于 Spring Boot + Vue 的面向中小型商超的进销存管理系统的设计与实现》
> 技术基座：**RuoYi-Vue v3.9.1**（后端，JDK8）+ **RuoYi-Vue3**（前端，Vue3 + Vite + Element Plus）

面向 1–3 家门店的小型商超，覆盖 **采购 → 库存 → 销售 → 往来 → 报表** 全链路，并包含**前台收银**、**扫码收款到账播报**、**AI 经营日报**三个扩展模块。

| 规模 | 数量 |
|---|---|
| 业务页面 | 19 个（+ 首页） |
| 业务模块 | 22 个 |
| 数据库表 | 56 张（业务表 25 + RuoYi 系统表 18 + Quartz 11 + 代码生成 2） |
| 核心事务链 | 8 条 |

---

## 功能一览

| 业务域 | 功能 |
|---|---|
| 基础资料 | 商品信息（条码/批次/效期）、商品分类、供应商、会员 |
| 采购 | 采购订单（分批到货自动推进状态）、采购入库（审核即执行）、采购退货（应付红冲） |
| 销售 | 销售开单 POS（保存即生效、FEFO 拆批、成本快照）、前台收银（扫码加购/找零/收款码）、销售退货（原批次回增、成本还原） |
| 库存 | 库存查询（批次/临期/低库存）、库存流水（全链路追溯）、库存盘点（盘盈盘亏自动生成调整单）、期初 Excel 导入 |
| 往来 | 收付款登记（一对多核销）、应付台账、应收台账 |
| 报表 | 销售统计（毛利/毛利率/畅销排行）、库存预警（低库存 + 临期） |
| 扩展 | 扫码收款与到账语音播报（支付宝沙箱 / 微信模拟）、AI 经营日报（定时任务）、站内公告 |

**核心设计**：库存双轨（现存量 + 只增不改的流水）、批次效期 FEFO、个别计价成本核算、审核即执行 + 红字纠错、单店模型。

---

## 目录结构

```
├── backend/            RuoYi-Vue v3.9.1 后端（JDK8 / Spring Boot 2.5.15 + 原生 MyBatis）
│   ├── ruoyi-admin/    启动模块 + 业务 Controller（com.ruoyi.jxc.controller）
│   ├── ruoyi-system/   业务 Service / Mapper / 实体（com.ruoyi.jxc.*）
│   ├── ruoyi-quartz/   定时任务（临期预警、AI 日报）
│   └── sql/            RuoYi 基座建表与初始数据（ry_20250522.sql / quartz.sql）
├── frontend/           RuoYi-Vue3 前端（Vue 3.5 + Vite 6 + Element Plus 2.13）
│   └── src/views/jxc/  19 个业务页面
├── sql/                业务库脚本（建库建表 / 演示数据 / 菜单授权 / AI 与支付参数）
└── docs/               设计方案、数据库设计、自审与执行报告、部署报告等
```

---

## 环境要求

| 组件 | 版本 |
|---|---|
| JDK | **8**（RuoYi 3.9.1 依赖 JDK8，勿用 17） |
| Maven | 3.6+ |
| Node.js | 18+ |
| MySQL | 8.0（utf8mb4） |
| Redis | 5.x |

---

## 快速开始

### 1. 初始化数据库（顺序敏感）

```bash
# ① 建库 + 业务表（脚本内含 CREATE DATABASE ry_jxc，可重复执行）
mysql -u root -p < sql/jxc_schema.sql

# ② RuoYi 基座表与初始数据（含 admin 账号）、定时任务表
mysql -u root -p ry_jxc < backend/sql/ry_20250522.sql
mysql -u root -p ry_jxc < backend/sql/quartz.sql

# ③ 演示数据与业务字典
mysql -u root -p ry_jxc < sql/jxc_data_init.sql

# ④ 菜单与授权（依次执行全部 jxc_menu_*.sql）
for f in sql/jxc_menu_*.sql; do mysql -u root -p ry_jxc < "$f"; done

# ⑤ 可选：AI 日报 / 扫码收款参数、隐藏部分基座菜单
mysql -u root -p ry_jxc < sql/jxc_ai_config.sql
mysql -u root -p ry_jxc < sql/jxc_ai_job.sql
mysql -u root -p ry_jxc < sql/jxc_pay_init.sql
mysql -u root -p ry_jxc < sql/jxc_menu_hide.sql
```

### 2. 配置口令（不要把口令写进代码）

复制 `.env.example` 为 `.env`（已被 `.gitignore` 忽略），填入口令后导出环境变量：

```bash
# Git Bash
export DB_PASSWORD='你的MySQL口令' DRUID_PASSWORD='Druid控制台口令'
# PowerShell
$env:DB_PASSWORD='你的MySQL口令'; $env:DRUID_PASSWORD='Druid控制台口令'
```

后端数据源与 Druid 控制台口令均从环境变量读取（见 `application-druid.yml`）：
`DB_PASSWORD`（必填）、`DB_USER`（默认 root）、`DRUID_PASSWORD`、`DRUID_USER`（默认 ruoyi）。

### 3. 启动

```bash
# ① Redis
redis-server --port 6379

# ② 后端（8080）
cd backend && mvn clean package -DskipTests
java -jar ruoyi-admin/target/ruoyi-admin.jar --server.port=8080

# ③ 前端（80）
cd frontend && npm install && npm run dev
```

浏览器访问 `http://localhost/`，演示账号 **admin / admin123**。

> 提示：登录验证码默认关闭（`sys.account.captchaEnabled=false`），生产部署请在「系统设置 → 参数设置」中开启；
> 若后端没有监听 8080，请检查环境变量 `SERVER__PORT` 是否覆盖了端口配置。

---

## 8 条核心事务链

| 链 | 触发动作 | 事务内完成 |
|---|---|---|
| 入库联动 | 审核采购入库单 | 现存量增加 → 流水 → 应付台账 → 采购订单回写 → 单据状态 |
| 销售 FEFO | 保存销售单 | 近效期先出拆批 → 原子扣库存 → 流水 → 成本快照 → 应收 |
| 退货红冲 | 审核采购/销售退货 | 原批次扣减或回增 → 流水 → 应付/应收负数红冲 |
| 盘点调整 | 审核盘点单 | 盘盈生成入库单 / 盘亏生成出库单 → 库存与流水联动 → 单号回写 |
| 往来核销 | 保存收付款单 | 逐笔原子核销（不得超过余额）→ 已核销/余额/状态联动 |
| 期初建账 | 确认期初导入 | 校验 → 写现存量 → 期初流水（空账批次才允许） |
| 临期预警 | 定时任务每日 08:00 | 扫描 30 天内到期批次 → 生成站内公告（幂等） |
| 流水追溯 | 全系统 | 库存流水只增不改，现存量 = Σ 流水变动 |

已审核/已生效单据**禁止修改与删除**，纠错只能走退货或红冲，全程保留审计痕迹。

---

## 文档

| 文档 | 内容 |
|---|---|
| `docs/毕设调研与规划设计方案.md` | 开源项目调研 + 完整设计方案 |
| `docs/database_design.md` | 逐表设计说明、状态机、ER 图 |
| `docs/self_review_report.md` | 数据库自审报告（10 项清单） |
| `docs/execution_report.md` | 建库建表执行与回读核验报告 |
| `docs/deploy_report.md` | 部署报告 |
| `docs/codegen_report.md` | 代码生成链路记录 |
| `docs/系统功能取舍说明.md` | 基座功能保留与隐藏的取舍说明 |

---

## 已知限制

- **单店模型**：业务表不含店铺/门店字段，不支持多店数据隔离与分店报表
- **权限**：支持菜单与按钮级权限，但不支持行级数据隔离（无「只看自己单据」）
- **支付**：支付宝为沙箱通道、微信为模拟通道；正式收款需自行接入商户资质
- **AI 日报**：未配置 `jxc.ai.apiKey` 时自动降级为统计模板
- **测试**：无自动化测试，验收依赖人工用例
- **前端依赖**：未提交 `package-lock.json`，`npm install` 可能拉到不同次版本

---

## 许可证与致谢

- 本项目以 **MIT 许可证**开源，详见 [LICENSE](LICENSE)
- `backend/`、`frontend/` 基于 [RuoYi-Vue](https://github.com/yangzongzhuan/RuoYi-Vue) / RuoYi-Vue3 二次开发（MIT，Copyright © 2018 RuoYi），保留其原始许可证
- 业务模型参考 [jshERP](https://github.com/jishenghua/jshERP)（GPL，**仅参考设计思路，未复制代码**）
- 演示数据（供应商、会员姓名与手机号等）均为虚构，仅用于功能演示
