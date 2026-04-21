@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: 公开文件仓库管理工具 (Windows 版)
:: 使用方法: file-manager.bat [命令] [文件路径]

set REPO_DIR=%~dp0

:: 颜色代码
for /F %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set RED=!ESC![31m
set GREEN=!ESC![32m
set YELLOW=!ESC![33m
set BLUE=!ESC![34m
set NC=!ESC![0m

if "%1"=="" goto help
if "%1"=="help" goto help
if "%1"=="add" goto add
if "%1"=="rm" goto remove
if "%1"=="del" goto remove
if "%1"=="ls" goto list
if "%1"=="list" goto list
if "%1"=="url" goto url
if "%1"=="link" goto url
if "%1"=="sync" goto sync
if "%1"=="pull" goto sync
if "%1"=="log" goto log
goto help

:help
echo.
echo ========================================
echo    公开文件仓库管理工具 (Windows)
echo ========================================
echo.
echo 用法:
echo   file-manager.bat 命令 [参数]
echo.
echo 命令:
echo   add 文件 [目标路径]    添加文件到仓库
echo                          示例: file-manager.bat add test.mp3
echo                          示例: file-manager.bat add test.mp3 audio\
echo.
echo   rm 文件路径            删除仓库中的文件
echo                          示例: file-manager.bat rm test.mp3
echo.
echo   ls [目录]              列出仓库文件
echo                          示例: file-manager.bat ls
echo.
echo   url 文件路径           获取文件的 CDN 直链
echo                          示例: file-manager.bat url test.mp3
echo.
echo   sync                   同步远程仓库到本地
echo   log                    查看提交历史
echo   help                   显示帮助信息
echo.
echo CDN 链接格式:
echo   https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/文件路径
echo.
goto end

:add
if "%2"=="" (
    echo 错误: 请指定要添加的文件
    goto end
)

cd /d "%REPO_DIR%"

:: 先拉取最新更改
git pull origin main --quiet 2>nul

set source_file=%2
set target_path=%3

:: 检查源文件是否存在
if not exist "%source_file%" (
    echo 错误: 文件 '%source_file%' 不存在
    goto end
)

:: 获取文件名
for %%f in ("%source_file%") do set filename=%%~nxf

:: 复制文件
if "%target_path%"=="" (
    set dest_file=!filename!
) else (
    if not exist "%target_path%" mkdir "%target_path%"
    set dest_file=!target_path!!filename!
)

copy /Y "%source_file%" "!dest_file!" >nul
git add "!dest_file!"
git commit -m "Add: !filename!"
git push origin main

echo.
echo ✓ 文件添加成功!
echo CDN 链接:
echo https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/!dest_file!
goto end

:remove
if "%2"=="" (
    echo 错误: 请指定要删除的文件路径
    goto end
)

cd /d "%REPO_DIR%"

:: 先拉取最新更改
git pull origin main --quiet 2>nul

if not exist "%2" (
    echo 错误: 文件 '%2' 在仓库中不存在
    goto end
)

git rm "%2"
git commit -m "Remove: %2"
git push origin main

echo.
echo ✓ 文件删除成功!
goto end

:list
cd /d "%REPO_DIR%"
echo.
echo 仓库文件列表:
echo.
dir /b /s /a-d 2>nul | findstr /v ".git" | findstr /v "file-manager"
goto end

:url
if "%2"=="" (
    echo 错误: 请指定文件路径
    goto end
)

echo.
echo CDN 直链:
echo https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/%2
echo.
echo 原始链接:
echo https://raw.githubusercontent.com/Daizihan0/public-files/main/%2
goto end

:sync
cd /d "%REPO_DIR%"
git pull origin main
echo.
echo ✓ 同步完成
goto end

:log
cd /d "%REPO_DIR%"
git log --oneline -10
goto end

:end
endlocal
