# 网易云 OpenAPI 直链接入计划

## 状态
已完成（两条同步路线均落地：本地上传真同步 + 网易云扫码授权后真同步；统一验证通过）

## 第二轮补充（本地上传 + 页面扫码授权）
- 背景：用户明确「本地和网易云都要」，网易云 API 不能白申请；截图暴露旧 outchain 弱同步的「现在打开链接一起听」文案误导。
- 网易云授权做进页面：`NetEaseOpenApi` 扩展 `configure()`（运行时注入凭证，仅内存）、`createQrSession()`、`poll()`（803 成功注入实名 token）；`RoomService`/`RoomServlet` 新增管理员接口 `/room/netease/status|qrcode|qrpoll|configure`。
- 本地上传真同步：`SpaceUploads.saveRoomMusic()` 落盘 `/static/uploads/room/music/{roomId}`；`/room/music/upload` 上传后加入歌单；`RoomService.SITE_AUDIO` 正则识别站内音频为可同步直链；前端歌单加「⬆ 上传本地音频」。
- 前端：`room.jsp` 管理员授权弹窗（凭证可选填 + 二维码 + 3s 轮询）、站内音频 media.src 补 ctx、修正误导文案（「点播放键一起听」）；`app.css` 补 queue-upload/auth、二维码弹窗样式。
- 权限：授权配置/二维码/轮询/状态仅管理员（isAdmin）；解析与上传需登录 + 房间成员。
- 验证：`mvn package` 通过；签名与 CLI 抓包仍一致（MATCH=true）；JSTL c:if/c:choose 配对；JS node --check 通过；站内音频路径识别（带/不带 ctx）正确、PDF 不误判；坏 key 被拒、配置状态脱敏；war 已部署 Tomcat，新接口未登录 401 说明注册生效。
- 使用：管理员进听歌房 → 歌单 → 「🔑 网易云授权」→（如未预置凭证则填 AppID/PrivateKey）→ 获取二维码 → 网易云 App 扫码 → 成功后全房网易云歌走直链同步；本地音频直接上传即同步。重启进程需重新扫码授权。

## 目标与边界
- 目标：听歌房中的网易云歌曲链接先通过官方 OpenAPI 解析为音频直链；成功时走现有 WebSocket 时间轴强同步，失败时回退官方 outchain 播放器弱同步。
- In：`RoomService` 链接识别保持兼容；新增服务端签名与解析；新增房间内解析接口；前端异步解析后装载媒体。
- Out：不做歌词逐字同步、不做真实语音、不接入非官方接口、不把任何密钥写入源码/配置/Git。
- 密钥来源：仅 JVM 系统属性或环境变量 `YIQIBA_NETEASE_APP_ID`、`YIQIBA_NETEASE_PRIVATE_KEY`；未配置时功能自动降级。

## 需求→步骤映射
1. 官方协议核实 → 已用官方 CLI 抓包确认：`https://openncm.music.163.com`、POST JSON、公共参数 appId/signType/timestamp/device/bizContent/sign；签名串为按键排序后的 `k=v&...`，RSA-SHA256 + Base64。
2. 服务端实现 → `util/NetEaseOpenApi.java`：配置读取、签名、匿名登录、歌曲详情/播放地址解析、错误脱敏。
3. 权限与接口 → `RoomServlet` 增加 `/room/music/resolve`，校验登录与房间成员身份；`RoomService` 暴露成员校验。
4. 前端接入 → `room.jsp` 对网易云链接异步解析；成功走 `audio` 强同步，失败回退 iframe。
5. 验证 → Maven 编译打包；Java 签名串与抓包样例比对；部署后通过真实页面验证强同步与降级路径。

## 风险与缓解
- 私密凭据已泄露：不落盘、不提交；用户选择仅本地测试，正式使用前必须重置。
- 权限限制：歌曲可能因版权/VIP/设备参数不可用；解析失败必须回退外链并提示。
- 播放地址带时效参数：每次进入房间重新解析，不在数据库缓存音频 URL。
- 外部接口超时：连接 5 秒、读取 10 秒；失败不阻塞页面装载。

## 验证方式
- 构建：`mvn -q clean package`，退出码 0。
- 签名：用本地生成的测试 RSA 私钥复现官方 CLI 抓包签名，结果必须相等。
- 功能：`http://localhost:18080/yiqiba` 创建/进入听歌房，观察强同步或外链降级；服务端日志不得出现密钥。
- 安全：全仓 grep 确认无 `AppSecret`、`PrivateKey` 明文值与密钥字段写入前端。

## 回滚
- 代码改动可通过备份/手工删除新增类与前端分支回滚；数据库无结构变更。
- 回退后网易云链接恢复为原 outchain 弱同步播放器。

## 不卡死计数
- 当前 0 次失败。

## 落地记录
- 新增 `util/NetEaseOpenApi.java`：凭证从系统属性/环境变量读取（YIQIBA_NETEASE_APP_ID / PRIVATE_KEY / ACCESS_TOKEN / DEVICE_ID）；签名 `k=v&` 排序 + RSA-SHA256/Base64；匿名登录短缓存；播放地址解析；错误脱敏；连接 5s / 读取 10s。
- `RoomService.resolveMusic(roomId, viewerId, ref)`：成员校验 + 调解析层；失败抛 BusinessException 由前端降级。
- `RoomServlet` 新增 `GET /room/music/resolve`：未登录 401，业务失败返回 JSON code=1。
- `room.jsp`：网易云链接异步解析，成功走 audio 强同步（audio error 时回退 iframe），失败回退 outchain；新增 `neteaseResolved` 标志。
- 部署：新 war 已复制到 Tomcat webapps，应用 HTTP 200，接口已注册，新类已加载。

## 验证结果
- `mvn clean package` 退出码 0。
- Java 签名与官方 CLI 抓包签名完全一致（MATCH=true，344 字符 Base64）。
- token 参与签名、状态脱敏、歌曲 ID 提取（分享文案 / /song/ 两种格式）均正确。
- 未配置凭证时 `resolve()` 正确抛出「网易云接口未配置凭证」，前端降级路径成立。
- 全仓 grep：无 AppSecret/PrivateKey 明文，前端无密钥字段。
- room.jsp 内联脚本 `node --check` 通过。

## 关键约束（务必知悉）
- 官方「获取播放地址」接口需要**实名登录用户 accessToken**；仅 AppID + PrivateKey 只能匿名登录，匿名令牌拿不到播放直链。
- 用户截图中的 AppSecret / PrivateKey 已在聊天中明文暴露，正式使用前必须到网易云开放平台重置。
- 要启用直链强同步，需向 JVM 注入 `yiqiba.netease.accessToken`（扫码登录后的实名令牌）；不注入则听歌房保持原 outchain 弱同步，功能不受影响。
