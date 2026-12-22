package cn.yiqiba.web.servlet;

import cn.yiqiba.entity.SpaceLife;
import cn.yiqiba.entity.SpaceMoment;
import cn.yiqiba.entity.SpaceProfile;
import cn.yiqiba.entity.User;
import cn.yiqiba.service.ServiceFactory;
import cn.yiqiba.util.BusinessException;
import cn.yiqiba.util.JsonUtil;
import cn.yiqiba.util.SpaceUploads;
import cn.yiqiba.web.BaseServlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Date;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** 我的空间：主页、照片墙、留言板、说说、项目、生活、归档。 */
@WebServlet("/space/*")
@MultipartConfig(maxFileSize = 20L * 1024 * 1024, maxRequestSize = 60L * 1024 * 1024)
public class SpaceServlet extends BaseServlet {

    private static final List<String> PAGES = Arrays.asList(
            "", "photos", "messages", "moments", "projects", "life", "archive", "diary");

    private static final Map<String, String> VIEWS = new LinkedHashMap<>();

    static {
        VIEWS.put("", "space");
        VIEWS.put("photos", "space-photos");
        VIEWS.put("messages", "space-messages");
        VIEWS.put("moments", "space-moments");
        VIEWS.put("projects", "space-projects");
        VIEWS.put("life", "space-life");
        VIEWS.put("archive", "space-archive");
        VIEWS.put("diary", "space-diary");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String page = page(req);
        if (!PAGES.contains(page)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        User loginUser = currentUser(req);
        long ownerId = ownerId(req, loginUser);
        User owner = ServiceFactory.user().findById(ownerId);
        if (owner == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        boolean isOwner = ownerId == loginUser.getUserId();

        // 日记仅自己可见
        if ("diary".equals(page) && !isOwner) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        SpaceProfile profile = ServiceFactory.space().profile(ownerId);
        req.setAttribute("owner", owner);
        req.setAttribute("ownerId", ownerId);
        req.setAttribute("isOwner", isOwner);
        req.setAttribute("spacePage", page);
        req.setAttribute("profile", profile);
        req.setAttribute("welcome", profile == null ? null : profile.getWelcome());
        req.setAttribute("music", profile == null || profile.getMusicUrl() == null ? null : profile);
        req.setAttribute("bg", ServiceFactory.space().pageBackground(ownerId, pageKey(page)));
        req.setAttribute("currentUser", loginUser);

        if (isOwner) {
            req.setAttribute("focusStats", ServiceFactory.focus().stats(ownerId));
            req.setAttribute("myRooms", ServiceFactory.room().listMy(ownerId));
            req.setAttribute("myGoals", ServiceFactory.goal().listMy(ownerId));
            List<Map<String, Object>> rawPosts = ServiceFactory.post().listByUser(ownerId);
            req.setAttribute("myPosts", rawPosts);
            req.setAttribute("myPostFeed", ServiceFactory.post().buildFeed(loginUser, rawPosts));
        } else if (page.isEmpty()) {
            // 访客空间首页只展示对方公开发布的动态，用与本人“我的发布”相同的卡片数据
            List<Map<String, Object>> posts = ServiceFactory.post().listByUser(ownerId);
            posts.removeIf(post -> !"APPROVED".equals(String.valueOf(post.get("status"))));
            req.setAttribute("myPosts", posts);
            req.setAttribute("myPostFeed", ServiceFactory.post().buildFeed(loginUser, posts));
        }

        switch (page) {
            case "photos":
                req.setAttribute("photos", ServiceFactory.space().photos(ownerId, isOwner));
                break;
            case "messages":
                req.setAttribute("messages", ServiceFactory.space().messages(ownerId));
                break;
            case "moments":
                req.setAttribute("moments", ServiceFactory.space().moments(ownerId));
                break;
            case "projects":
                req.setAttribute("projects", ServiceFactory.space().projects(ownerId));
                break;
            case "life":
                req.setAttribute("lifeItems", ServiceFactory.space().lifeItems(ownerId));
                String item = param(req, "item");
                req.setAttribute("selectedId", item);
                req.setAttribute("selectedItem", isBlank(item) ? null
                        : ServiceFactory.space().lifeItem(ownerId, parseLong(item)));
                req.setAttribute("selectedGroup", param(req, "group"));
                break;
            case "archive":
                req.setAttribute("archiveItems", archive(ownerId));
                break;
            case "diary":
                prepareDiary(req, ownerId);
                break;
            default:
                break;
        }
        forward(req, resp, VIEWS.get(page));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = currentUser(req);
        String page = page(req);
        String action = param(req, "action");
        String back = "/space" + (page.isEmpty() ? "" : "/" + page);
        try {
            if ("addMessage".equals(action)) {
                long target = parseLong(param(req, "ownerId"));
                if (target <= 0) {
                    target = loginUser.getUserId();
                }
                if (ServiceFactory.user().findById(target) == null) {
                    throw new BusinessException("空间不存在");
                }
                ServiceFactory.space().addMessage(target, loginUser, param(req, "content"));
                flash(req, "留言已发布");
                redirect(req, resp, "/space/messages?id=" + target);
                return;
            }

            long me = loginUser.getUserId();
            long id = parseLong(param(req, "id"));
            switch (action == null ? "" : action) {
                case "saveProfile": {
                    if (id > 0 && id != me) {
                        throw new BusinessException("只能修改自己的资料");
                    }
                    String avatarUrl = null;
                    for (Part part : multipartParts(req)) {
                        if ("avatar".equals(part.getName())) {
                            avatarUrl = SpaceUploads.saveAvatar(part, req);
                            break;
                        }
                    }
                    User updated = ServiceFactory.user().updateProfile(me, param(req, "nickname"), avatarUrl);
                    req.getSession().setAttribute("loginUser", updated);
                    flash(req, "资料已更新");
                    redirect(req, resp, back + "?id=" + me);
                    return;
                }
                case "saveWelcome":
                    ServiceFactory.space().saveWelcome(me, param(req, "text"));
                    flash(req, "欢迎语已保存");
                    redirect(req, resp, "/space");
                    return;
                case "uploadBg": {
                    boolean box = "box".equals(param(req, "target"));
                    String key = pageKey(page(req));
                    Map<String, String> current = ServiceFactory.space().pageBackground(me, key);
                    String currentBg = current.get(box ? "boxBgUrl" : "bgUrl");
                    if (!isBlank(currentBg)) {
                        throw new BusinessException("请先恢复默认背景，再重新上传");
                    }
                    String url = SpaceUploads.saveImage(req.getPart("bg"), req);
                    if (url == null) {
                        throw new BusinessException("请选择背景图片");
                    }
                    ServiceFactory.space().savePageBackground(me, key, box, url);
                    if (isAjax(req)) {
                        Map<String, Object> data = new LinkedHashMap<>();
                        data.put("target", box ? "box" : "page");
                        data.put("url", url);
                        JsonUtil.ok(resp, box ? "内容框背景已更新" : "页面背景已更新", data);
                        return;
                    }
                    flash(req, box ? "内容框背景已更新" : "页面背景已更新");
                    redirect(req, resp, back + "?id=" + me);
                    return;
                }
                case "clearBg": {
                    boolean box = "box".equals(param(req, "target"));
                    ServiceFactory.space().savePageBackground(me, pageKey(page(req)), box, null);
                    if (isAjax(req)) {
                        Map<String, Object> data = new LinkedHashMap<>();
                        data.put("target", box ? "box" : "page");
                        data.put("url", null);
                        JsonUtil.ok(resp, box ? "内容框背景已恢复，可重新上传" : "页面背景已恢复，可重新上传", data);
                        return;
                    }
                    flash(req, box ? "内容框背景已恢复，可重新上传" : "页面背景已恢复，可重新上传");
                    redirect(req, resp, back + "?id=" + me);
                    return;
                }
                case "uploadMusic": {
                    SpaceProfile currentProfile = ServiceFactory.space().profile(me);
                    if (currentProfile != null && !isBlank(currentProfile.getMusicUrl())) {
                        throw new BusinessException("请先删除当前音乐，再重新上传");
                    }
                    String url = SpaceUploads.saveMusic(req.getPart("music"), req);
                    if (url == null) {
                        throw new BusinessException("请选择音乐文件");
                    }
                    String name = req.getPart("music").getSubmittedFileName();
                    ServiceFactory.space().saveMusic(me, url, name == null || name.isEmpty() ? "背景音乐" : name);
                    flash(req, "背景音乐已上传");
                    redirect(req, resp, "/space");
                    return;
                }
                case "deleteMusic":
                    ServiceFactory.space().deleteMusic(me);
                    flash(req, "背景音乐已删除");
                    redirect(req, resp, "/space");
                    return;
                case "addPhoto":
                    ServiceFactory.space().addPhoto(me, SpaceUploads.saveImage(req.getPart("photo"), req),
                            param(req, "description"), req.getParameter("public") != null);
                    flash(req, "照片已上传");
                    redirect(req, resp, "/space/photos?id=" + me);
                    return;
                case "togglePhoto":
                    ServiceFactory.space().setPhotoPublic(me, id, "1".equals(param(req, "public")));
                    flash(req, "照片可见性已更新");
                    redirect(req, resp, "/space/photos?id=" + me);
                    return;
                case "deletePhoto":
                    ServiceFactory.space().deletePhoto(me, id);
                    flash(req, "照片已删除");
                    redirect(req, resp, "/space/photos?id=" + me);
                    return;
                case "deleteMessage":
                    ServiceFactory.space().deleteMessage(me, id);
                    flash(req, "留言已删除");
                    redirect(req, resp, "/space/messages?id=" + me);
                    return;
                case "addMoment": {
                    List<String> images = new ArrayList<>();
                    for (Part part : multipartParts(req)) {
                        if ("images".equals(part.getName()) && part.getSize() > 0 && images.size() < 9) {
                            String url = SpaceUploads.saveImage(part, req);
                            if (url != null) {
                                images.add(url);
                            }
                        }
                    }
                    ServiceFactory.space().addMoment(me, param(req, "content"), images,
                            param(req, "location"), param(req, "weather"), param(req, "temp"), param(req, "tags"));
                    flash(req, "说说已发布");
                    redirect(req, resp, "/space/moments?id=" + me);
                    return;
                }
                case "deleteMoment":
                    ServiceFactory.space().deleteMoment(me, id);
                    flash(req, "说说已删除");
                    redirect(req, resp, "/space/moments?id=" + me);
                    return;
                case "addProject":
                    ServiceFactory.space().addProject(me, param(req, "name"), param(req, "url"), param(req, "description"));
                    flash(req, "项目已添加");
                    redirect(req, resp, "/space/projects?id=" + me);
                    return;
                case "deleteProject":
                    ServiceFactory.space().deleteProject(me, id);
                    flash(req, "项目已删除");
                    redirect(req, resp, "/space/projects?id=" + me);
                    return;
                case "addLife": {
                    String group = param(req, "group");
                    List<String> images = new ArrayList<>();
                    for (Part part : multipartParts(req)) {
                        if ("images".equals(part.getName()) && part.getSize() > 0 && images.size() < 12) {
                            String url = SpaceUploads.saveImage(part, req);
                            if (url != null) {
                                images.add(url);
                            }
                        }
                    }
                    long newId = ServiceFactory.space().addLife(me, group, param(req, "name"),
                            param(req, "content"), images.isEmpty() ? null : String.join(",", images));
                    flash(req, "条目已创建");
                    redirect(req, resp, "/space/life?item=" + newId + "&group="
                            + java.net.URLEncoder.encode(group == null ? "" : group, "UTF-8") + "&id=" + me);
                    return;
                }
                case "saveLife": {
                    SpaceLife life = ServiceFactory.space().lifeItem(me, id);
                    if (life == null) {
                        throw new BusinessException("条目不存在");
                    }
                    List<String> images = new ArrayList<>();
                    if (life.getImages() != null && !life.getImages().isEmpty()) {
                        images.addAll(Arrays.asList(life.getImages().split(",")));
                    }
                    for (Part part : multipartParts(req)) {
                        if ("images".equals(part.getName()) && part.getSize() > 0 && images.size() < 12) {
                            String url = SpaceUploads.saveImage(part, req);
                            if (url != null) {
                                images.add(url);
                            }
                        }
                    }
                    ServiceFactory.space().saveLife(me, id, param(req, "content"),
                            images.isEmpty() ? null : String.join(",", images));
                    flash(req, "条目已保存");
                    redirect(req, resp, "/space/life?item=" + id + "&group="
                            + java.net.URLEncoder.encode(life.getGroupName(), "UTF-8") + "&id=" + me);
                    return;
                }
                case "saveDiary": {
                    String date = param(req, "date");
                    ServiceFactory.space().saveDiary(me, date, param(req, "meals"), param(req, "timeline"),
                            param(req, "murmurs"), param(req, "gratitude"));
                    flash(req, "已保存 " + date + " 的日记");
                    redirect(req, resp, "/space/diary?date=" + date);
                    return;
                }
                case "deleteLife": {
                    SpaceLife life = ServiceFactory.space().lifeItem(me, id);
                    ServiceFactory.space().deleteLife(me, id);
                    flash(req, "条目已删除");
                    redirect(req, resp, "/space/life?group="
                            + java.net.URLEncoder.encode(life == null || life.getGroupName() == null
                            ? "" : life.getGroupName(), "UTF-8") + "&id=" + me);
                    return;
                }
                default:
                    flashError(req, "未知操作");
                    redirect(req, resp, back + "?id=" + me);
                    return;
            }
        } catch (BusinessException e) {
            if (isAjax(req)) {
                JsonUtil.fail(resp, e.getMessage());
                return;
            }
            flashError(req, e.getMessage());
            redirect(req, resp, back + "?id=" + loginUser.getUserId());
        } catch (Exception e) {
            if (isAjax(req)) {
                JsonUtil.fail(resp, "操作失败，请稍后再试");
                return;
            }
            flashError(req, "操作失败，请稍后再试");
            redirect(req, resp, back + "?id=" + loginUser.getUserId());
        }
    }

    private boolean isAjax(HttpServletRequest req) {
        String requestedWith = req.getHeader("X-Requested-With");
        String accept = req.getHeader("Accept");
        return "XMLHttpRequest".equals(requestedWith) || (accept != null && accept.contains("application/json"));
    }

    private String page(HttpServletRequest req) {
        String path = req.getPathInfo();
        return path == null ? "" : path.replaceFirst("^/", "");
    }

    private long ownerId(HttpServletRequest req, User loginUser) {
        String id = param(req, "id");
        long value = parseLong(id);
        return value > 0 ? value : loginUser.getUserId();
    }

    /** 背景按页面隔离：主页用 home，其余用页面名。 */
    private String pageKey(String page) {
        return page == null || page.isEmpty() ? "home" : page;
    }

    private long parseLong(String value) {
        try {
            return Long.parseLong(value);
        } catch (Exception e) {
            return 0L;
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private List<Part> multipartParts(HttpServletRequest req) throws IOException, ServletException {
        String contentType = req.getContentType();
        if (contentType == null || !contentType.toLowerCase().startsWith("multipart/")) {
            return new ArrayList<>();
        }
        return new ArrayList<>(req.getParts());
    }

    /** 四象限日记：当天内容 + 月历数据。 */
    private void prepareDiary(HttpServletRequest req, long ownerId) {
        LocalDate today = LocalDate.now();
        LocalDate selected;
        try {
            String date = param(req, "date");
            selected = date == null || date.isEmpty() ? today : LocalDate.parse(date);
        } catch (Exception e) {
            selected = today;
        }
        String dateStr = selected.toString();
        req.setAttribute("diaryDate", dateStr);
        req.setAttribute("diary", ServiceFactory.space().diary(ownerId, dateStr));
        req.setAttribute("todayStr", today.toString());

        YearMonth ym;
        try {
            String year = param(req, "year");
            String month = param(req, "month");
            ym = year == null || year.isEmpty() || month == null || month.isEmpty()
                    ? YearMonth.from(selected)
                    : YearMonth.of(Integer.parseInt(year), Integer.parseInt(month));
        } catch (Exception e) {
            ym = YearMonth.from(selected);
        }
        req.setAttribute("calYear", ym.getYear());
        req.setAttribute("calMonth", ym.getMonthValue());
        req.setAttribute("calPrev", ym.minusMonths(1));
        req.setAttribute("calNext", ym.plusMonths(1));
        req.setAttribute("writtenDates",
                new HashSet<>(ServiceFactory.space().diaryDates(ownerId, ym.toString())));

        List<Integer> blanks = new ArrayList<>();
        int firstDow = ym.atDay(1).getDayOfWeek().getValue();
        for (int i = 1; i < firstDow; i++) {
            blanks.add(i);
        }
        req.setAttribute("blanks", blanks);
        req.setAttribute("daysInMonth", ym.lengthOfMonth());
    }

    /** 归档：说说按年月分组，时间倒序。 */
    private List<Map<String, Object>> archive(long ownerId) {
        List<Map<String, Object>> items = new ArrayList<>();
        SimpleDateFormat full = new SimpleDateFormat("yyyy-MM-dd HH:mm");
        SimpleDateFormat month = new SimpleDateFormat("yyyy 年 MM 月");
        SimpleDateFormat day = new SimpleDateFormat("dd");
        for (SpaceMoment moment : ServiceFactory.space().moments(ownerId)) {
            Date time = moment.getCreateTime() == null ? new Date() : moment.getCreateTime();
            String text = moment.getContent() == null ? "" : moment.getContent().trim();
            if (text.length() > 40) {
                text = text.substring(0, 40) + "…";
            }
            Map<String, Object> item = new LinkedHashMap<>();
            item.put("id", moment.getMomentId());
            item.put("title", text);
            item.put("date", full.format(time));
            item.put("month", month.format(time));
            item.put("day", day.format(time));
            items.add(item);
        }
        return items;
    }
}
