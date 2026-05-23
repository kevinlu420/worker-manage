@echo off
REM 员工信息管理系统 - Windows 快速启动脚本

echo.
echo ======================================
echo  员工信息管理系统 - Quick Start
echo ======================================
echo.

setlocal enabledelayedexpansion

REM 检查 JDK
echo [1/4] 检查 JDK...
java -version >nul 2>&1
if errorlevel 1 (
    echo ❌ 未找到 JDK，请先安装 Java 8+
    goto :error
)
for /f "tokens=2" %%i in ('java -version 2^>^&1 ^| findstr /r "version"') do set JAVA_VERSION=%%i
echo ✅ JDK 已安装：%JAVA_VERSION%

REM 检查 Maven
echo.
echo [2/4] 检查 Maven...
mvn --version >nul 2>&1
if errorlevel 1 (
    echo ❌ 未找到 Maven，请先安装 Maven 3.6+
    goto :error
)
for /f "tokens=3" %%i in ('mvn --version ^| findstr /r "Apache Maven"') do set MAVEN_VERSION=%%i
echo ✅ Maven 已安装：%MAVEN_VERSION%

REM 清理并构建
echo.
echo [3/4] 清理旧构建并更新依赖（首次可能需要几分钟）...
call mvn clean
if errorlevel 1 (
    echo ❌ Maven clean 失败
    goto :error
)

echo.
echo [4/4] 编译项目...
call mvn compile -DskipTests
if errorlevel 1 (
    echo ❌ Maven compile 失败，请检查错误日志
    goto :error
)

echo.
echo ======================================
echo  ✅ 构建成功！
echo ======================================
echo.
echo 下一步，请在 src/main/resources/application.properties 中
echo 修改数据库连接配置，然后运行：
echo.
echo   mvn spring-boot:run
echo.
echo 或者：
echo.
echo   mvn package -DskipTests
echo   java -jar target/worker-manage-0.0.1-SNAPSHOT.jar
echo.
echo 默认地址：http://localhost:8080/login
echo 测试账号：user / password (或) admin / adminpass
echo.
pause
goto :end

:error
echo.
echo ❌ 构建失败，请检查错误信息
echo.
pause
exit /b 1

:end

