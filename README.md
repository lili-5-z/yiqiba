# 一起吧 · Yiqiba

> 陪伴式同步共伴平台：专注自习、同步听歌、观影共读、语音交流、共享目标打卡、发现动态与个人空间。

## 技术栈

- **后端**：Java 8、Servlet 3.1、JSP 2.3 / JSTL 1.2、WebSocket 1.1
- **数据层**：MySQL 8、DBCP2 连接池、Apache DBUtils
- **工具库**：fastjson2、BCrypt、Maven
- **部署**：WAR 包、Tomcat 9
- **前端**：JSP + 原生 JavaScript + CSS

## 主要功能

- **用户与认证**：注册、登录、BCrypt 密码哈希、实名认证、角色权限（普通用户 / 审核员 / 管理员）
- **陪伴房间**：专注自习、一起听歌、一起观影、一起共读、一起说话；支持创建、审核、加入、退出、举报、聊天与弹幕
- **同步播放**：WebSocket 时间轴同步、控场者控制、播放进度同步、网易云扫码授权与歌曲解析、本地音频上传
- **房间在线人数**：基于心跳的实时在线统计，列表与详情页每 15 秒刷新
- **共享目标**：创建目标、每日打卡、连续天数、成员管理
- **发现动态**：发布、审核、评论、点赞、收藏、房间关联
- **个人空间**：日记、生活、相册、项目、动态与消息
- **管理后台**：用户管理、内容审核、敏感词管理、数据概览

## 快速开始

### 1. 环境要求

- JDK 8 或更高版本
- Maven 3.6+
- MySQL 8+
- Tomcat 9

### 2. 初始化数据库

首次安装按顺序执行：

```bash
mysql -u root -p yiqiba < sql/schema.sql
mysql -u root -p yiqiba < sql/data.sql
```

`sql/migrate_*.sql` 用于已有数据库的增量升级，请按实际版本按需执行。

### 3. 配置数据库连接

复制示例配置并填写本地真实账号密码：

```bash
cp src/main/resources/db.properties.example src/main/resources/db.properties
```

`db.properties` 已被 `.gitignore` 忽略，不会提交到仓库。也可以通过 JVM 系统属性覆盖：

```bash
-Dyiqiba.jdbc.url=jdbc:mysql://localhost:3306/yiqiba
-Dyiqiba.jdbc.username=your_username
-Dyiqiba.jdbc.password=your_password
```

### 4. 构建与部署

```bash
mvn clean package
```

将 `target/yiqiba.war` 部署到 Tomcat 的 `webapps` 目录，访问：

```text
http://localhost:8080/yiqiba/
```

Windows 下也可以使用项目根目录的 `start.bat` 一键构建、部署并启动到 `18080` 端口。

## 演示账号

| 账号 | 角色 |
|---|---|
| `admin` | 管理员 |
| `auditor` | 审核员 |
| `xiaochen` / `xiaoyu` / `xiaolin` / `newbie` | 普通用户 |

演示密码统一为 `123456`，仅用于本地开发与验收，请勿在生产环境使用。

## 目录结构

```text
yiqiba/
├── sql/                       # 建表、增量迁移与演示数据
├── src/main/java/             # Servlet / Service / DAO / Entity / Util / WebSocket
├── src/main/resources/        # 数据库配置示例（真实配置不入库）
├── src/main/webapp/           # JSP、静态资源与上传目录
├── pom.xml                    # Maven 构建配置
└── start.bat                  # Windows 一键启动脚本
```

## 安全说明

- 数据库真实配置 `db.properties`、环境变量文件与各类密钥文件均已被 `.gitignore` 排除。
- 网易云 OpenAPI 凭证通过 JVM 系统属性或环境变量注入，不写入源码。
- 播放直链能力受网易云开放平台账号权限约束；本地上传音频不依赖第三方版权接口。
- 生产部署前请修改全部演示账号密码，并使用独立的数据库账号。

## 许可证

本项目基于 [GPL-3.0](LICENSE) 许可证开源。
