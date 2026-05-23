# 员工信息管理系统 - 部署手册

本文档说明如何在本地使用 MySQL 部署并运行本项目（Spring Boot + Thymeleaf + MySQL）。

## 前置条件
- JDK 11 或更高版本
- Maven
- MySQL 数据库

## 数据库准备

1. 登录 MySQL（以 root 用户为例）：

   mysql -u root -p

2. 创建数据库和用户（示例）：

   CREATE DATABASE worker_db CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
   CREATE USER 'worker_user'@'localhost' IDENTIFIED BY 'strong_password';
   GRANT ALL PRIVILEGES ON worker_db.* TO 'worker_user'@'localhost';
   FLUSH PRIVILEGES;

3. （可选）插入示例数据：

   USE worker_db;
   CREATE TABLE IF NOT EXISTS employees (
     id BIGINT PRIMARY KEY AUTO_INCREMENT,
     name VARCHAR(255),
     email VARCHAR(255),
     department VARCHAR(255),
     hire_date DATE
   );

## 修改应用配置

编辑 `src/main/resources/application.properties`，修改数据库连接信息：

spring.datasource.url=jdbc:mysql://localhost:3306/worker_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8
spring.datasource.username=worker_user
spring.datasource.password=strong_password

提示：如果使用 `root` 帐号或不同端口/主机，请相应调整 URL/用户名/密码。

## 构建并运行

在项目根目录下运行：

```powershell
mvn clean package -DskipTests
java -jar target/worker-manage-0.0.1-SNAPSHOT.jar
```

应用默认在 `http://localhost:8080/employees` 提供员工管理页面。

## 默认账号
项目内置了两个示例用户（用于演示）：
- 用户名：`user` 密码：`password`，角色：USER（可以查看、编辑、新增）
- 用户名：`admin` 密码：`adminpass`，角色：ADMIN（拥有删除权限）

登录页面： `http://localhost:8080/login`

## 常见问题

- 如果应用无法连接到数据库，检查 `application.properties` 中的 URL、用户名、密码是否正确，并确保 MySQL 正在运行且允许来自该主机的连接。
- 如果需要将应用部署到生产环境，建议：
  - 使用独立的 application-*.properties 并通过环境变量或容器注入敏感信息（不要把密码写死在源码里）。
  - 将 `spring.jpa.hibernate.ddl-auto` 设为 `validate` 或在生产中使用数据库迁移工具（如 Flyway / Liquibase）。

## 说明
该示例为入门级员工管理系统，包含员工列表、新增/编辑/删除功能和简单页面。可根据需要扩展字段、添加分页、搜索、认证等功能。

