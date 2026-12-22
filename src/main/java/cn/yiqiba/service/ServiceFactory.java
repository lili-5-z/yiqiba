package cn.yiqiba.service;

/** 业务层工厂：Servlet 通过它获取单例 Service，隔离 DAO 依赖。 */
public final class ServiceFactory {

    private static final UserService USER = new UserService();
    private static final RoomService ROOM = new RoomService();
    private static final FocusService FOCUS = new FocusService();
    private static final GoalService GOAL = new GoalService();
    private static final SpaceService SPACE = new SpaceService();
    private static final AdminService ADMIN = new AdminService();
    private static final AdminUserService ADMIN_USER = new AdminUserService();
    private static final SensitiveWordService SENSITIVE = new SensitiveWordService();
    private static final PostService POST = new PostService();
    private static final MessageService MESSAGE = new MessageService();
    private static final ReportService REPORT = new ReportService();
    private static final AssistantService ASSISTANT = new AssistantService();

    private ServiceFactory() {
    }

    public static UserService user() { return USER; }
    public static RoomService room() { return ROOM; }
    public static FocusService focus() { return FOCUS; }
    public static GoalService goal() { return GOAL; }
    public static SpaceService space() { return SPACE; }
    public static AdminService admin() { return ADMIN; }
    public static AdminUserService adminUser() { return ADMIN_USER; }
    public static SensitiveWordService sensitive() { return SENSITIVE; }
    public static PostService post() { return POST; }
    public static MessageService message() { return MESSAGE; }
    public static ReportService report() { return REPORT; }
    public static AssistantService assistant() { return ASSISTANT; }
}
