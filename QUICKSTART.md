# 快速启动指南

本项目已包含以下功能：
- ✅ 分页与搜索（Spring Data JPA 分页 + 模糊搜索）
- ✅ 表单校验（Bean Validation，含姓名非空、邮箱格式等）
- ✅ 用户认证与授权（Spring Security，内置两个账号）
- ✅ Linux 部署手册（见 README-Linux-部署.md）

## 项目结构总览

```
src/main/java/com/example/workermanage/
├── WorkerManageApplication.java      # 启动类
├── model/Employee.java               # 实体（含 @NotBlank、@Email 等校验注解）
├── repository/EmployeeRepository.java # 数据访问层（含自定义搜索方法）
├── service/EmployeeService.java      # 业务层（实现分页与搜索逻辑）
├── controller/EmployeeController.java # 控制层（含分页、搜索、认证权限控制）
└── config/SecurityConfig.java        # Spring Security 配置

src/main/resources/
├── templates/
│   ├── list.html   # 员工列表页（含搜索框+分页导航）
│   ├── form.html   # 新增/编辑表单页（含字段验证提示）
│   └── login.html  # 登录页
├── static/
│   └── style.css   # 样式文件
├── application.properties # 数据库配置（已在你的文件中）
└── data.sql        # 初始化数据（启动时自动插入示例记录）
```

## 前置要求

- JDK 8+（推荐 JDK 11 或更高）
- Maven 3.6+
- MySQL 5.7+（已配置在 application.properties 中）

## 一、验证和修复依赖

最新 pom.xml 中已使用 `mysql-connector-j 8.0.33`（现代驱动）。如果你的本地 Maven 缓存较旧，请清理缓存：

```powershell
# Windows PowerShell
cd E:\gitTest\worker-manage
mvn clean
# 或者删除本地��存目录：
Remove-Item -Recurse -Force $env:USERPROFILE\.m2\repository\com\mysql
Remove-Item -Recurse -Force $env:USERPROFILE\.m2\repository\mysql
```

## 二、修改数据库配置（重要）

打开 `src/main/resources/application.properties`，根据你的数据库环境修改：

**当前配置：**
```ini
spring.datasource.url=jdbc:mysql://8.213.150.157:3306/worker_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8
spring.datasource.username=root
spring.datasource.password=123456
```

**如果使用本地数据库，改为：**
```ini
spring.datasource.url=jdbc:mysql://localhost:3306/worker_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8
spring.datasource.username=root
spring.datasource.password=你的密码
```

## 三、初始化数据库（如果没有创建过）

在 MySQL 中执行（或参考 README-Linux-部署.md）：

```sql
CREATE DATABASE worker_db CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE worker_db;
-- 表会由 Hibernate 自动创建（通过 spring.jpa.hibernate.ddl-auto=update）
```

## 四、构建并运行项目

```powershell
# 构建
mvn clean package -DskipTests

# 运行（方式1：直接 java -jar）
java -jar target/worker-manage-0.0.1-SNAPSHOT.jar

# 运行（方式2：用 Maven 插件）
mvn spring-boot:run
```

## 五、访问应用

- **应用主页**：http://localhost:8080/employees
- **登录页**：http://localhost:8080/login

**内置测试账号：**
- 普通用户：
  - ���户名： `user`
  - 密码： `password`
  - 权限：查看和编辑员工

- 管理员：
  - 用户名： `admin`
  - 密码： `adminpass`
  - 权限：查看、编辑、**删除**员工

## 六、功能演示

### 1. 分页与搜索
- 在列表页的搜索框中输入关键词（姓名或邮箱）
- 分页导航自动显示，可点击"上一页"/"下一页"
- 搜索关键词在分页时保持

### 2. 表单校验
- 新增/编辑员工时：
  - 姓名为必填
  - 邮箱必须符合 email 格式
  - 部门最多 255 字符
- 验证失败时，表单下方红色显示错误提示

### 3. 认证与授权
- 访问列表、新增、编辑需要登录
- 只有 ADMIN 角色可以删除员工
- 普通用户点击删除按钮时不显示

## 七、常见问题

### Q: 启动时报 "Failed to load driver class com.mysql.cj.jdbc.Driver"
A: 说明 Maven 依赖未正确下载。执行 `mvn clean install -DskipTests` 重新拉取依赖，或删除本地 .m2 缓存后重试。

### Q: 数据库连接 timeout
A: 检查：
- MySQL 是否运行：`mysql -u root -p`
- 数据库 URL、用户名、密码是否正确
- 防火墙是否阻止 3306 端口
- 远程数据库需要检查 bind-address 配置

### Q: 初始化数据没有被插入
A: `src/main/resources/data.sql` 会在应用启动时执行（仅当表不存在时）。如果表已存在，需要手动执行 SQL。

### Q: 想要禁用自动建表
A: 修改 `application.properties` 中 `spring.jpa.hibernate.ddl-auto=validate`（生产推荐）。

## 八、项目配置详情

- **Spring Boot**：2.7.12
- **Java**：1.8+（兼容到 2.7）
- **JPA/Hibernate**：自动建表与 ORM
- **Thymeleaf**：服务端模板引擎
- **Spring Security**：内存用户认证（可扩展到数据库）
- **Bean Validation**：javax.validation 标准校验
- **MySQL 驱动**：mysql-connector-j 8.0.33

## 九、扩展建议

如果需要进一步定制：

1. **使用数据库用户认证**：创建 User 表，实现 UserDetailsService
2. **添加日志系统**：集成 SLF4J + Logback
3. **使用 Flyway 管理数据库迁移**：避免 ddl-auto 自动创建的不可控性
4. **前端框架升级**：集成 Bootstrap、Vue.js 等
5. **API 文档**：集成 Springdoc-OpenAPI (Swagger)

---

**最后：** 如果启动过程中还有问题，请提供完整的错误日志，我会帮你进一步排查。

