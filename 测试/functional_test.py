# -*- coding: utf-8 -*-
"""一起吧功能测试：通过真实 HTTP 请求与 MySQL 状态核对执行业务用例。"""
import csv
import json
import os
import subprocess
import time
from datetime import datetime
from urllib.parse import urlparse

import requests

BASE = os.environ.get("YQB_BASE_URL", "http://localhost:18080/yiqiba")
OUT_DIR = os.path.dirname(os.path.abspath(__file__))
DB_USER = os.environ.get("YQB_MYSQL_USER", "root")
DB_NAME = os.environ.get("YQB_MYSQL_DB", "yiqiba")
# 演示账号密码不写入脚本，运行时通过环境变量提供
DEMO_USER = os.environ.get("YQB_DEMO_USER", "xiaoyu")
DEMO_PWD = os.environ.get("YQB_DEMO_PWD", "")
AUDITOR_USER = os.environ.get("YQB_AUDITOR_USER", "auditor")
AUDITOR_PWD = os.environ.get("YQB_AUDITOR_PWD", "")
ADMIN_USER = os.environ.get("YQB_ADMIN_USER", "admin")
ADMIN_PWD = os.environ.get("YQB_ADMIN_PWD", "")
MARK = "FT" + datetime.now().strftime("%m%d%H%M%S")
RESULTS = []
CREATED_POSTS = []


def body(response):
    response.encoding = "utf-8"
    return response.text


def location(response):
    value = response.headers.get("Location", "")
    return value.replace(urlparse(BASE).scheme + "://" + urlparse(BASE).netloc, "")


def record(case_id, module, name, precondition, steps, expected, actual, passed):
    RESULTS.append({
        "用例编号": case_id,
        "测试模块": module,
        "用例标题": name,
        "前置条件": precondition,
        "测试步骤": steps,
        "预期结果": expected,
        "实际结果": actual,
        "结论": "通过" if passed else "未通过",
    })
    print(("PASS" if passed else "FAIL"), case_id, name, "|", actual)


def login(username, password):
    session = requests.Session()
    response = session.post(BASE + "/login", data={"username": username, "password": password},
                            allow_redirects=False, timeout=20)
    return session, response


def db_query(sql):
    password = os.environ.get("YQB_MYSQL_PWD")
    if not password:
        raise RuntimeError("请设置环境变量 YQB_MYSQL_PWD 后再运行数据库核对用例")
    env = os.environ.copy()
    env["MYSQL_PWD"] = password
    proc = subprocess.run([
        "mysql", "--default-character-set=utf8mb4", "-u", DB_USER, "-D", DB_NAME, "-N", "-B", "-e", sql
    ], capture_output=True, text=True, encoding="utf-8", errors="replace", env=env, timeout=20)
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr.strip() or "MySQL query failed")
    return proc.stdout.strip()


def sql_string(value):
    return "'" + value.replace("'", "''") + "'"


def find_post(title):
    row = db_query("SELECT post_id,status,IFNULL(reject_reason,''),LEFT(content,500) FROM post WHERE title=" + sql_string(title))
    if not row:
        return None
    parts = row.split("\t", 3)
    return {"id": int(parts[0]), "status": parts[1], "reason": parts[2], "content": parts[3] if len(parts) > 3 else ""}


def publish(session, title, content):
    return session.post(BASE + "/discover", data={
        "action": "publish", "title": title, "category": "功能测试", "tags": "测试", "content": content
    }, allow_redirects=False, timeout=25)


def delete_post(session, post_id):
    try:
        session.post(BASE + "/discover", data={"action": "post/delete", "postId": post_id},
                     headers={"X-Requested-With": "XMLHttpRequest"}, timeout=20)
    except Exception as exc:
        print("cleanup warning", post_id, exc)


def main():
    missing = [name for name, value in (
        ("YQB_MYSQL_PWD", os.environ.get("YQB_MYSQL_PWD", "")),
        ("YQB_DEMO_PWD", DEMO_PWD),
        ("YQB_AUDITOR_PWD", AUDITOR_PWD),
        ("YQB_ADMIN_PWD", ADMIN_PWD),
    ) if not value]
    if missing:
        raise RuntimeError("运行功能测试前请设置环境变量：" + ", ".join(missing))

    # FT-001 游客浏览
    r = requests.get(BASE + "/home", timeout=20)
    ok = r.status_code == 200 and "一起吧" in body(r) and "自习室" in body(r)
    record("FT-001", "首页", "游客浏览首页与自习室", "应用已启动，数据库已有演示数据",
           "不登录，GET /home", "返回200，展示平台名称、自习室及目标内容",
           "HTTP %d，平台/自习室内容%s" % (r.status_code, "齐全" if ok else "缺失"), ok)

    # FT-002 未登录浏览器访问受限页面
    r = requests.get(BASE + "/message", allow_redirects=False, timeout=20)
    ok = r.status_code == 302 and "/login" in location(r) and "redirect" in location(r)
    record("FT-002", "权限控制", "未登录访问消息中心", "浏览器会话未登录",
           "GET /message，不跟随重定向", "拦截并302跳转登录页，携带redirect回跳参数",
           "HTTP %d，Location=%s" % (r.status_code, location(r)), ok)

    # FT-003 未登录 Ajax 访问受限接口
    r = requests.get(BASE + "/message",
                     headers={"X-Requested-With": "XMLHttpRequest"}, allow_redirects=False, timeout=20)
    ok = r.status_code == 401 and "请先登录" in body(r)
    record("FT-003", "权限控制", "未登录Ajax请求返回401", "未登录；请求头X-Requested-With=XMLHttpRequest",
           "GET /message（AuthFilter保护路径）", "不跳登录页，返回401及JSON提示",
           "HTTP %d，响应=%s" % (r.status_code, body(r)[:100]), ok)

    # FT-004 错误账号密码
    session, r = login("ft_not_exist_" + MARK, "wrong-password")
    ok = r.status_code == 200 and "账号或密码错误" in body(r)
    record("FT-004", "用户认证", "错误账号密码登录", "使用不存在的测试账号，避免锁定真实账号",
           "POST /login，提交错误账号密码", "停留登录页并提示账号或密码错误，不建立登录态",
           "HTTP %d，错误提示%s" % (r.status_code, "正确" if ok else "缺失"), ok)

    # FT-005 普通用户登录
    user, r = login(DEMO_USER, DEMO_PWD)
    profile = user.get(BASE + "/profile", timeout=20)
    ok = r.status_code == 302 and profile.status_code == 200 and "小雨" in body(profile)
    record("FT-005", "用户认证", "普通用户正确登录", "演示普通账号可用",
           "POST /login；再GET /profile", "登录302跳转；会话有效；个人空间显示当前用户",
           "登录HTTP %d，空间HTTP %d，用户标识%s" % (r.status_code, profile.status_code, "正确" if ok else "异常"), ok)

    # FT-006 普通用户越权后台
    r = user.get(BASE + "/admin/users", allow_redirects=False, timeout=20)
    ok = r.status_code == 403
    record("FT-006", "权限控制", "普通用户越权访问用户管理", "已登录普通用户xiaoyu",
           "GET /admin/users", "AuthFilter拒绝，返回403，不展示后台数据",
           "HTTP %d" % r.status_code, ok)

    # FT-007 审核员访问内容审核
    auditor, ar = login(AUDITOR_USER, AUDITOR_PWD)
    r = auditor.get(BASE + "/admin/content", timeout=20)
    ok = ar.status_code == 302 and r.status_code == 200 and "内容审核" in body(r)
    record("FT-007", "角色权限", "审核员访问内容审核", "演示审核员账号可用",
           "审核员登录；GET /admin/content", "允许访问内容审核页面",
           "登录HTTP %d，审核页HTTP %d" % (ar.status_code, r.status_code), ok)

    # FT-008 审核员访问管理员专属页
    r = auditor.get(BASE + "/admin/users", allow_redirects=False, timeout=20)
    ok = r.status_code == 403
    record("FT-008", "角色权限", "审核员访问用户管理被拒", "已登录审核员auditor",
           "GET /admin/users", "管理员专属路径返回403",
           "HTTP %d" % r.status_code, ok)

    # FT-009 管理员后台
    admin, ar = login(ADMIN_USER, ADMIN_PWD)
    r = admin.get(BASE + "/admin/dashboard", timeout=20)
    ok = ar.status_code == 302 and r.status_code == 200 and "运营概览" in body(r)
    record("FT-009", "角色权限", "管理员访问运营概览", "演示管理员账号可用",
           "管理员登录；GET /admin/dashboard", "允许访问并显示运营概览",
           "登录HTTP %d，概览HTTP %d" % (ar.status_code, r.status_code), ok)

    # FT-010 注册实时查重
    r1 = requests.get(BASE + "/check-username", params={"username": "admin"}, timeout=20)
    available_username = "ft" + datetime.now().strftime("%H%M%S") + "ab"
    r2 = requests.get(BASE + "/check-username", params={"username": available_username}, timeout=20)
    j1, j2 = r1.json(), r2.json()
    ok = j1.get("data", {}).get("available") is False and j2.get("data", {}).get("available") is True
    record("FT-010", "用户注册", "账号实时查重", "admin已存在；随机账号未注册",
           "分别GET /check-username?username=admin/随机账号", "已存在返回available=false；新账号返回true",
           "admin=%s；新账号=%s" % (j1.get("data", {}).get("available"), j2.get("data", {}).get("available")), ok)

    # FT-011 注册两次密码不一致
    r = requests.post(BASE + "/register", data={
        "username": "ft_register_" + MARK, "nickname": "测试", "email": "",
        "password": "abc12345", "confirmPassword": "abc12346"
    }, allow_redirects=False, timeout=20)
    exists = db_query("SELECT COUNT(*) FROM user WHERE username=" + sql_string("ft_register_" + MARK))
    ok = r.status_code == 200 and "两次输入的密码不一致" in body(r) and exists == "0"
    record("FT-011", "用户注册", "两次密码不一致拦截", "使用全新随机账号",
           "POST /register，两次密码不同；查询user表", "页面提示不一致，数据库不新增账号",
           "HTTP %d，提示%s，数据库账号数=%s" % (r.status_code, "正确" if "两次输入的密码不一致" in body(r) else "缺失", exists), ok)

    # FT-012 标题长度异常
    title = MARK + "短标题"
    r = publish(user, "x", "这是功能测试正文，长度超过十个字，用于验证标题过短时不能发布。")
    post = find_post("x")
    ok = r.status_code == 302 and "action=create" in location(r) and post is None
    record("FT-012", "动态发布", "标题过短边界校验", "已登录普通用户；准备1字标题和合法正文",
           "POST /discover(action=publish)；查询post表", "返回发布页并提示标题需2-100字；不生成数据",
           "HTTP %d，Location=%s，数据=%s" % (r.status_code, location(r), "未生成" if post is None else "异常生成"), ok)

    # FT-013 高危敏感词
    high_title = MARK + "高危拦截"
    high_content = "这是用于验证高危敏感词拦截的功能测试正文，包含赌博二字，应当无法发布。"
    r = publish(user, high_title, high_content)
    post = find_post(high_title)
    ok = r.status_code == 302 and "action=create" in location(r) and post is None
    record("FT-013", "内容风控", "高危敏感词禁止发布", "敏感词库中“赌博”为HIGH",
           "发布含高危词动态；查询post表", "返回发布页提示无法发布；数据库无记录",
           "HTTP %d，Location=%s，数据=%s" % (r.status_code, location(r), "未生成" if post is None else str(post)), ok)

    # FT-014 正常动态直接通过
    normal_title = MARK + "正常发布"
    normal_content = "今天完成了功能测试用例设计，也复查了数据库约束，这是一段正常的测试正文。"
    r = publish(user, normal_title, normal_content)
    post = find_post(normal_title)
    ok = r.status_code == 302 and post is not None and post["status"] == "APPROVED"
    if post:
        CREATED_POSTS.append(post["id"])
    record("FT-014", "动态发布", "正常内容发布后直接上架", "已登录；标题正文合法且不命中敏感词",
           "发布正常动态；查询post.status", "发布成功，状态直接为APPROVED",
           "HTTP %d，数据库=%s" % (r.status_code, post), ok)

    # FT-015 低危敏感词进入待审核
    low_title = MARK + "低危待审"
    low_content = "这是一段用于验证低危词流程的测试正文，其中出现代购一词，应该进入人工审核。"
    r = publish(user, low_title, low_content)
    low_post = find_post(low_title)
    ok = r.status_code == 302 and low_post is not None and low_post["status"] == "PENDING"
    if low_post:
        CREATED_POSTS.append(low_post["id"])
    record("FT-015", "内容风控", "低危敏感词进入待审核", "敏感词库中“代购”为LOW",
           "发布含低危词动态；查询post.status", "记录保存但状态为PENDING，不直接上架",
           "HTTP %d，数据库=%s" % (r.status_code, low_post), ok)

    # FT-016 管理员驳回并填写理由
    if low_post:
        r = admin.post(BASE + "/admin/content/reject", data={
            "id": low_post["id"], "reason": "功能测试驳回：含广告营销信息"
        }, allow_redirects=False, timeout=20)
        rejected = find_post(low_title)
        ok = r.status_code == 302 and rejected["status"] == "REJECTED" and "功能测试驳回" in rejected["reason"]
        actual = "HTTP %d，数据库=%s" % (r.status_code, rejected)
    else:
        ok, actual = False, "前置低危动态未创建，无法执行驳回"
    record("FT-016", "内容审核", "管理员驳回动态并留痕理由", "FT-015已产生PENDING动态；管理员已登录",
           "POST /admin/content/reject(id,reason)；查询post", "状态变REJECTED，reject_reason保存驳回理由",
           actual, ok)

    # FT-017 中危敏感词打码后待审核
    medium_title = MARK + "中危打码"
    medium_content = "这是一段用于验证中危词处理的功能测试正文，其中出现废物一词，系统应该自动打码。"
    r = publish(user, medium_title, medium_content)
    medium_post = find_post(medium_title)
    ok = (medium_post is not None and medium_post["status"] == "PENDING"
          and "废物" not in medium_post["content"] and "**" in medium_post["content"])
    if medium_post:
        CREATED_POSTS.append(medium_post["id"])
    record("FT-017", "内容风控", "中危敏感词自动打码并送审", "敏感词库中“废物”为MEDIUM",
           "发布含中危词动态；查询status和content", "敏感词按原词长度替换为星号，状态PENDING",
           "数据库=%s" % medium_post, ok)

    # FT-018 XSS白名单净化
    xss_title = MARK + "XSS净化"
    xss_content = "<p>这是用于验证富文本安全的测试正文，内容长度超过十个字。</p><script>alert(1)</script>"
    r = publish(user, xss_title, xss_content)
    xss_post = find_post(xss_title)
    ok = (xss_post is not None and xss_post["status"] == "APPROVED"
          and "<script" not in xss_post["content"].lower() and "alert(1)" not in xss_post["content"])
    if xss_post:
        CREATED_POSTS.append(xss_post["id"])
    record("FT-018", "安全校验", "富文本XSS白名单净化", "已登录；正文包含合法p标签和script攻击片段",
           "发布动态；查询数据库存储内容", "script及事件代码被移除，合法正文保留",
           "数据库=%s" % xss_post, ok)

    # FT-019 管理员审核通过并记录审核时间
    approve_title = MARK + "审核通过"
    approve_content = "这是一段用于验证审核通过流程的测试正文，其中出现兼职一词，应先等待人工审核。"
    publish(user, approve_title, approve_content)
    pending_post = find_post(approve_title)
    if pending_post:
        CREATED_POSTS.append(pending_post["id"])
        r = admin.post(BASE + "/admin/content/pass", data={"id": pending_post["id"]},
                       allow_redirects=False, timeout=20)
        approved = find_post(approve_title)
        audit_time = db_query("SELECT IFNULL(audit_time,'') FROM post WHERE post_id=%d" % pending_post["id"])
        ok = (pending_post["status"] == "PENDING" and r.status_code == 302
              and approved is not None and approved["status"] == "APPROVED" and bool(audit_time))
        actual = "审核前=%s，审核后=%s，audit_time=%s" % (pending_post["status"], approved, audit_time)
    else:
        ok, actual = False, "待审核测试动态未创建"
    record("FT-019", "内容审核", "管理员审核通过并记录审核时间", "新发布含低危词动态已进入PENDING；管理员已登录",
           "POST /admin/content/pass(id)；查询status与audit_time", "状态由PENDING变APPROVED，并写入审核时间",
           actual, ok)

    # 清理本次创建的动态（通过真实业务删除接口）
    for post_id in CREATED_POSTS:
        delete_post(user, post_id)
    remaining = db_query("SELECT COUNT(*) FROM post WHERE title LIKE " + sql_string(MARK + "%"))
    print("CLEANUP", MARK, "remaining=", remaining)

    # 保存真实执行结果
    stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    csv_path = os.path.join(OUT_DIR, "功能测试执行结果.csv")
    with open(csv_path, "w", encoding="utf-8-sig", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(RESULTS[0].keys()))
        writer.writeheader()
        writer.writerows(RESULTS)
    json_path = os.path.join(OUT_DIR, "功能测试执行结果.json")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump({"execution_time": datetime.now().isoformat(timespec="seconds"),
                   "base_url": BASE, "results": RESULTS}, f, ensure_ascii=False, indent=2)
    passed = sum(1 for item in RESULTS if item["结论"] == "通过")
    print("SUMMARY total=%d passed=%d failed=%d" % (len(RESULTS), passed, len(RESULTS) - passed))
    print("OUTPUT", csv_path)
    return 0 if passed == len(RESULTS) else 1


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    finally:
        # 尽量保证异常中断时也不遗留测试动态
        try:
            if CREATED_POSTS:
                session, _ = login(DEMO_USER, DEMO_PWD)
                for post_id in CREATED_POSTS:
                    delete_post(session, post_id)
        except Exception:
            pass
