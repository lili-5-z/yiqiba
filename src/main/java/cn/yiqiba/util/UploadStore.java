package cn.yiqiba.util;

import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

/**
 * 上传文件统一落盘。默认存放在 Tomcat 部署目录之外（catalina.base/yiqiba-data/uploads），
 * 这样重新打包部署、清空 webapps 时不会把用户上传的图片、头像和文件一起删掉。
 */
public final class UploadStore {

    /** 可通过 -Dyiqiba.upload.dir=绝对路径 覆盖存储目录。 */
    public static final String DIR_PROPERTY = "yiqiba.upload.dir";

    private UploadStore() {
    }

    /** 上传根目录。 */
    public static File root() {
        String custom = System.getProperty(DIR_PROPERTY);
        if (custom != null && !custom.trim().isEmpty()) {
            return new File(custom.trim());
        }
        String catalina = System.getProperty("catalina.base");
        if (catalina != null && !catalina.trim().isEmpty()) {
            return new File(catalina, "yiqiba-data" + File.separator + "uploads");
        }
        return new File(System.getProperty("user.home"), ".yiqiba" + File.separator + "uploads");
    }

    /**
     * 保存上传文件，返回站内访问路径 /static/uploads/...
     *
     * @param folder 子目录，可为空
     * @param ext    扩展名（不含点）
     */
    public static String save(Part part, String folder, String ext) throws IOException, BusinessException {
        String name = UUID.randomUUID().toString().replace("-", "") + "." + ext;
        File dir = folder == null || folder.trim().isEmpty() ? root() : new File(root(), folder);
        if (!dir.exists() && !dir.mkdirs()) {
            throw new BusinessException("文件存储目录不可用");
        }
        File target = new File(dir, name);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, target.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }
        String relative = folder == null || folder.trim().isEmpty() ? name : folder + "/" + name;
        return "/static/uploads/" + relative;
    }

    /** 把 /static/uploads/xxx 转成磁盘文件，越界或不存在返回 null。 */
    public static File resolveUrl(String url) {
        if (url == null) {
            return null;
        }
        String prefix = "/static/uploads/";
        String relative = url.startsWith(prefix) ? url.substring(prefix.length()) : url;
        return resolve(relative);
    }

    /** 解析 uploads 下的相对路径，越界或不存在返回 null。 */
    public static File resolve(String relative) {
        if (relative == null) {
            return null;
        }
        String clean = relative.replace('\\', '/');
        while (clean.startsWith("/")) {
            clean = clean.substring(1);
        }
        if (clean.isEmpty() || clean.contains("..")) {
            return null;
        }
        File base = root();
        File file = new File(base, clean);
        try {
            String basePath = base.getCanonicalPath();
            String filePath = file.getCanonicalPath();
            if (!filePath.equals(basePath) && !filePath.startsWith(basePath + File.separator)) {
                return null;
            }
        } catch (IOException e) {
            return null;
        }
        return file.isFile() ? file : null;
    }
}
