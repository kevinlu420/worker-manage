# 员工信息管理系统 — Linux 部署手册

本文档说明如何在 Linux（例如 CentOS/Ubuntu/Debian）服务器上部署本项目（Spring Boot + MySQL）。包含从数据库准备、构建 jar，到使用 systemd 管理服务的完整步骤。

## 前提条件
- JDK 11 或更高（OpenJDK）
- Maven（用于构建）
- MySQL 或 MariaDB
- 可选：Git

以下示例以 Ubuntu / Debian 为主要参考（使用 apt 包管理）。在 CentOS/RedHat 上将 apt 替换为 yum 或 dnf 并相应调整命令即可。

## 1. 在服务器上安装依赖

Ubuntu 示例：

```bash
sudo apt update
sudo apt install -y openjdk-11-jdk maven mysql-server git
```

CentOS 示例：

```bash
sudo yum install -y java-11-openjdk-devel maven mysql-server git
sudo systemctl enable --now mysqld
```

确认 Java 已安装：

```bash
java -version
```

## 2. 配置 MySQL

1) 启动并登录 MySQL：

```bash
sudo systemctl enable --now mysql    # 或 mysqld
sudo mysql -u root
```

2) 在 MySQL 中创建数据库与用户（示例）：

```sql
CREATE DATABASE worker_db CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'worker_user'@'localhost' IDENTIFIED BY 'strong_password';
GRANT ALL PRIVILEGES ON worker_db.* TO 'worker_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

3) （可选）如果服务器允许远程连接，请编辑 `/etc/mysql/mysql.conf.d/mysqld.cnf` 或 `/etc/mysql/my.cnf`，修改 `bind-address` 并重新启动 MySQL。注意开放防火墙端口（通常是 3306）并做好安全配置。

## 3. 获取并构建项目

在服务器某个目录下（例如 `/opt` 或 `/srv`）克隆并构建：

```bash
cd /opt
git clone <your-repo-url> worker-manage
cd worker-manage
# 若没有 git，可通过上传源码压缩包并解压

# 编辑 src/main/resources/application.properties 修改数据库连接：
# spring.datasource.url=jdbc:mysql://localhost:3306/worker_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8
# spring.datasource.username=worker_user
# spring.datasource.password=strong_password

mvn clean package -DskipTests

# 构建后会在 target/ 目录产生 jar：
ls -l target/worker-manage-*.jar
```

提示：建议不要将数据库密码写死在源码中。后面会示例如何使用环境变量或 systemd 的 Environment 来注入配置。

## 4. 运行 jar（临时测试）

```bash
java -jar target/worker-manage-0.0.1-SNAPSHOT.jar &
# 或者使用 nohup：
nohup java -jar target/worker-manage-0.0.1-SNAPSHOT.jar > /var/log/worker-manage.log 2>&1 &
```

访问： http://服务器IP:8080/login （内置账号：user/password，admin/adminpass）。

## 5. 使用 systemd 创建服务（推荐）

1) 创建一个运行用户：

```bash
sudo useradd -r -s /bin/false workerapp || true
sudo mkdir -p /opt/worker-manage
sudo chown workerapp:workerapp /opt/worker-manage
```

2) 将构建好的 jar 复制到 `/opt/worker-manage`：

```bash
sudo cp target/worker-manage-0.0.1-SNAPSHOT.jar /opt/worker-manage/worker-manage.jar
sudo chown workerapp:workerapp /opt/worker-manage/worker-manage.jar
```

3) 创建 systemd 单元文件 `/etc/systemd/system/worker-manage.service`（使用 root 编辑）：

```ini
[Unit]
Description=Worker Manage Spring Boot Application
After=network.target

[Service]
User=workerapp
Group=workerapp
WorkingDirectory=/opt/worker-manage
# 通过环境变量传入敏感配置，覆盖 application.properties 中相应属性
Environment="SPRING_DATASOURCE_URL=jdbc:mysql://localhost:3306/worker_db?useSSL=false&serverTimezone=UTC&characterEncoding=utf8"
Environment="SPRING_DATASOURCE_USERNAME=worker_user"
Environment="SPRING_DATASOURCE_PASSWORD=strong_password"
ExecStart=/usr/bin/java -jar /opt/worker-manage/worker-manage.jar
SuccessExitStatus=143
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
```

说明：Spring Boot 会从环境变量自动读取 `SPRING_DATASOURCE_*` 系列属性并覆盖配置文件中的值。

4) 重新加载 systemd 并启动服务：

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now worker-manage
sudo journalctl -u worker-manage -f
```

如果希望将日志写到指定文件，可以在 `ExecStart` 前使用 `StandardOutput`/`StandardError` 或让应用内部配置日志路径。

## 6. 防火墙与反向代理（可选）

- 若服务器上启用了防火墙（ufw、firewalld），请允许 8080 端口或将应用放在 Nginx 反向代理后面并仅对外暴露 80/443。

示例使用 Nginx 作为反向代理（将外部 80 转发到本地 8080）：

```nginx
server {
    listen 80;
    server_name example.com;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

随后启用并重载 Nginx：

```bash
sudo systemctl enable --now nginx
sudo nginx -s reload
```

若使用 HTTPS，请配置证书（推荐使用 Let's Encrypt / Certbot）。

## 7. 常见问题与排查

- 日志查看：
  - systemd 日志： `sudo journalctl -u worker-manage -n 200 --no-pager`
  - 如果使用 nohup： `tail -f /var/log/worker-manage.log`
- 数据库连接失败：确认 MySQL 正在运行，`application.properties` 或环境变量里的 URL/用户名/密码是否正确，以及防火墙是否阻止 3306。
- 端口占用：如果 8080 被占用，可以在 `application.properties` 中修改 `server.port`，或通过环境变量 `SERVER_PORT` 覆盖。

## 8. 安全建议

- 不要把生产密码写入源码或提交到版本控制。使用环境变量、Vault、Kubernetes Secrets 或系统级 secret 管理。
- 在生产环境关闭 `spring.jpa.hibernate.ddl-auto=update`，改为 `validate` 或使用 Flyway/Liquibase 进行受控迁移。
- 使用 HTTPS（TLS）保护应用流量。

## 9. 回滚与升级

- 升级流程示例：先在测试环境构建和验证新版本，然后在生产上执行：停止服务 -> 备份数据库（必要时）-> 替换 jar -> 启动服务 -> 验证。

```bash
sudo systemctl stop worker-manage
sudo cp /opt/worker-manage/worker-manage.jar /opt/worker-manage/worker-manage.jar.bak
sudo cp target/worker-manage-0.0.1-SNAPSHOT.jar /opt/worker-manage/worker-manage.jar
sudo chown workerapp:workerapp /opt/worker-manage/worker-manage.jar
sudo systemctl start worker-manage
```

如果新版本有问题，可用备份进行回滚。

---

如果你想，我可以为你生成一个可直接使用的 `worker-manage.service` 示例（含替换变量说明），或者生成一个 Dockerfile 与 docker-compose 部署示例。你希望哪个？

