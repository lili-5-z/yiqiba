# 「一起吧」测试资料说明

本目录保存课程设计文档第 6 章《系统测试》所需的全部测试脚本、原始结果、图表与截图。

## 零、单元测试（JUnit 5）

单元测试源码不在本目录，而是遵循 Maven 规范放在项目 `src/test/java`，共 13 个测试类、124 条用例，**不需要启动 Tomcat、不连接 MySQL、不访问外网**：

| 测试类 | 用例数 | 覆盖内容 |
| --- | ---: | --- |
| `util.PasswordUtilTest` | 8 | BCrypt 随机盐、cost 默认 8 / 系统属性覆盖 / 非法值回退、旧 hash 重哈希判断、校验兜底 |
| `util.BeanValidatorTest` | 15 | 必填、长度、账号/密码格式、数字解析与范围校验（含边界值） |
| `util.DfaTest` | 9 | 分级敏感词命中等级、大小写不敏感、重叠词打码、空字典与非法词容错 |
| `util.HtmlMinifierTest` | 5 | HTML 空白压缩、`pre/textarea/script/style` 原样保留、属性与中文安全 |
| `util.HtmlSanitizerTest` | 11 | 富文本白名单、脚本/事件/危险链接过滤、纯文本提取、HTML 判定与转义 |
| `util.JsonUtilTest` | 4 | 统一 `{code,msg,data}` 响应结构、业务成功/失败码、响应头 |
| `util.JdbcUtilsTest` | 4 | JDBC URL 性能参数自动补齐、用户配置优先、幂等性与边界 |
| `util.UploadStoreTest` | 9 | 上传根目录覆盖、UUID 落盘、URL 解析、路径穿越与目录访问防护 |
| `util.SpaceUploadsTest` | 17 | 图片 5MB / 音频附件 20MB / 视频 500MB 上限、扩展名白名单、各类上传目录 |
| `util.RoomPresenceTest` | 8 | 房间在线心跳去重、主动离开、清理房间、批量统计与非法 ID |
| `service.RoomServiceTest` | 8 | 站内/站外媒体直链识别、B 站与网易云链接规范化、内容形态分类 |
| `service.UserServiceTest` | 16 | 邮箱规范化、失败 5 次锁定 10 分钟、旧 cost hash 登录后自动升级、禁用账号、注册查重、资料修改（替身 DAO） |
| `web.filter.ResponsePerfFilterTest` | 10 | GZIP 压缩、HTML 压缩、静态长缓存头、POST/下载/Range 透传、已编码响应不重复压缩 |

运行方式（在 `yiqiba` 项目根目录）：

```bash
mvn test
```

- `pom.xml` 已添加 `junit-jupiter 5.10.2`（`test` 作用域，不会打入 WAR）与 `maven-surefire-plugin 3.2.5`。
- 运行报告位于 `target/surefire-reports/`，`mvn package` 会自动先跑全部单元测试。
- 后端 `UserService` 增加了包级可见的 `UserService(UserDao)` 构造器，仅用于测试注入替身 DAO，生产代码路径仍使用默认构造器。
- 上传相关测试通过 `-Dyiqiba.upload.dir` 指向 JUnit 临时目录，测试结束自动清理，不会写入真实上传目录。

## 一、功能测试

| 文件 | 说明 |
| --- | --- |
| `functional_test.py` | 功能自动化测试脚本。基于 Python requests 发起真实 HTTP 请求，并用 MySQL 查询核对数据库状态，共 19 条用例（FT-001 ~ FT-019），覆盖正常、边界与异常路径。 |
| `功能测试执行结果.csv` | 功能测试真实执行结果（UTF-8 BOM，Excel 可直接打开）。 |
| `功能测试执行结果.json` | 同上，JSON 格式，含执行时间与目标地址。 |

运行方式：先启动应用（默认 `http://localhost:18080/yiqiba`），确认 MySQL 中的 `yiqiba` 库已初始化。数据库密码不写入脚本，请通过环境变量提供（可选 `YQB_BASE_URL`、`YQB_MYSQL_USER`、`YQB_MYSQL_DB` 覆盖默认地址与库名）：

```bash
# Windows PowerShell
$env:YQB_MYSQL_PWD = "你的数据库密码"
$env:YQB_DEMO_PWD = "普通用户密码"
$env:YQB_AUDITOR_PWD = "审核员密码"
$env:YQB_ADMIN_PWD = "管理员密码"
python functional_test.py

# Git Bash / macOS / Linux
YQB_MYSQL_PWD=你的数据库密码 YQB_DEMO_PWD=普通用户密码 YQB_AUDITOR_PWD=审核员密码 YQB_ADMIN_PWD=管理员密码 python functional_test.py
```

脚本会在结束时通过业务删除接口清理本次创建的测试动态，不污染演示数据。

## 二、性能测试

| 文件 | 说明 |
| --- | --- |
| `yiqiba_perf.jmx` | JMeter 5.6.2 测试计划。30 线程、15 秒 Ramp-up、每线程循环 4 次，含登录、首页、发现页、房间列表、目标列表、账号查重(JSON) 六个采样器；含状态码、页面内容、JSON 业务码与关键字段断言。 |
| `yiqiba_step_load.jmx` | 阶梯加压计划：10 / 30 / 50 / 100 并发依次各运行 30 秒（5 秒爬坡）。 |
| `yiqiba_soak.jmx` | 稳定性浸泡计划：30 并发、15 秒爬坡、持续 600 秒（10 分钟）。 |
| `yiqiba_negative.jmx` | 异常与边界计划：错误密码、连续失败锁定、锁定期校验、未登录 401、过期会话 302、重复注册、JSON 业务失败等 11 个用例。 |
| `性能测试扩展报告_20261221.md` | 阶梯加压、浸泡稳定性、异常边界的执行结果与分析（含 GC/内存观察）。 |
| `result_20261216.jtl` | 第一轮执行原始结果。 |
| `result_20261216_v2.jtl` | 最终执行原始结果（文档采用此轮数据）。 |
| `性能测试摘要.json` | 从 jtl 计算出的关键指标：主样本 600、平均响应 66.97 ms、吞吐量 38.94 次/秒、错误率 0%。 |
| `性能测试汇总.csv` | 各场景平均响应、中位数、P90/P95/P99、吞吐量汇总。 |
| `perf_dashboard_20261216_v2/` | JMeter 生成的 HTML 性能仪表盘，打开 `index.html` 查看。 |
| `yiqiba_step_load_cli.jmx` | 阶梯加压的**非 GUI 精简副本**：去掉 8 个 GUI 结果监听器（ResultCollector），保留 24 个采样器与 40 条断言。 |
| `run_non_gui.sh` / `run_non_gui.bat` | 一键非 GUI 运行阶梯压测并生成 HTML 报告（Git Bash / Windows 双击均可）。 |
| `性能调优报告_20261222.md` | 2026-12-22 性能调优前后对比报告（登录 BCrypt、GZIP/HTML 压缩/缓存、连接池与索引）。 |
| `性能调优对比_非GUI_20261222.csv` | 优化前/后各并发、各采样器指标明细（UTF-8 BOM）。 |
| `perf_non_gui_20261222/` | 优化后非 GUI 压测生成的 HTML 仪表盘，打开 `index.html` 查看。 |
| `result_non_gui_20261222.jtl.gz` / `result_non_gui_baseline_20261222.jtl.gz` | 优化后 / 优化前非 GUI 原始 JTL（gzip 压缩，解压后可用 JMeter 打开）。 |

非 GUI 压测运行方式（推荐，避免 JMeter GUI 结果监听器拖慢压测机）：

```bat
:: Windows cmd（先启动应用）
cd /d C:\Users\chash\Desktop\一起吧\yiqiba\测试
C:\Users\chash\Desktop\apache-jmeter-5.6.2\bin\jmeter.bat -n -t yiqiba_step_load_cli.jmx ^
  -l result_non_gui.jtl -j jmeter_non_gui.log -e -o perf_non_gui_report
```

或直接运行 `run_non_gui.bat` / 在 Git Bash 执行 `bash run_non_gui.sh`，完成后打开 `perf_non_gui_*/index.html`。
原 `yiqiba_step_load.jmx` 仍可在 JMeter GUI 中打开查看/编辑。

2026-12-22 对比结果：登录均值 10 并发 215.6→104.3 ms、50 并发 1066.5→355.7 ms、100 并发 2045.0→760.8 ms；总吞吐 207→302、224→446、231→501、216→458 样本/s；发现页传输体积 77.2KB→8.5KB（-89%），全部 0 错误。详见 `性能调优报告_20261222.md`。

运行方式：启动应用后，用 JMeter 打开 `yiqiba_perf.jmx` 运行，可通过 `-J` 参数覆盖线程数与循环次数：

```bash
jmeter -n -t yiqiba_perf.jmx -l result.jtl -e -o dashboard

# 扩展测试
jmeter -n -t yiqiba_negative.jmx -l negative.jtl
jmeter -n -t yiqiba_step_load.jmx -l step.jtl
jmeter -n -t yiqiba_soak.jmx -l soak.jtl
```

统计口径注意：登录采样器含 POST /login 与随后跳转首页的子请求，仪表盘 Total 为 840 条，其中主样本 600 条，文档中的平均响应时间与吞吐量均按主样本口径计算。

扩展测试结果摘要（2026-12-21）：阶梯加压稳态吞吐约 299 主请求/秒，30 并发起延迟拐点明显，100 并发回落至 283 主请求/秒且 P95 1706ms；30 并发 10 分钟浸泡 0 错误、无 Full GC、老年代峰值占比 27.4%、前/后 5 分钟响应无退化；异常边界 11 用例全部通过。详见 `性能测试扩展报告_20261221.md`。

## 三、图表与截图

| 目录 | 说明 |
| --- | --- |
| `图表/` | 用例图、架构图、功能模块图、E-R 图、业务流程图、性能测试结果图、Git 提交日志截图。文档中图 2-1 ~ 图 3-4、图 6-1、图 8-1 均来自此处。 |
| `截图/` | 24 张功能页面原始截图（首页、登录、房间、发现、目标、个人空间、消息、后台等）。 |
| `截图/文档裁剪/` | 裁剪后的截图，供插入 Word 文档使用。文档中图 4-1 ~ 图 4-17 来自此处。 |

## 四、需要人工补充的截图

- **图 8-2 GitHub 仓库在线提交记录截图**：文档中已放置占位符。请登录 GitHub 进入 `https://github.com/lili-5-z/yiqiba`，打开 Commits 页面，截取包含作者头像、日期与 commit 说明的画面，保存为 `图表/图8-2_GitHub提交记录截图.png` 后替换文档中的占位段落。
