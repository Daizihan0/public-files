#!/bin/bash
# 公开文件仓库管理工具
# 使用方法: ./file-manager.sh [命令] [文件路径]

REPO_NAME="public-files"
REPO_URL="git@github.com:Daizihan0/public-files.git"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 仓库路径
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$SCRIPT_DIR"

show_help() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}   公开文件仓库管理工具${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
    echo -e "${YELLOW}用法:${NC}"
    echo "  ./file-manager.sh <命令> [参数]"
    echo ""
    echo -e "${YELLOW}命令:${NC}"
    echo -e "  ${GREEN}add <文件> [目标路径]${NC}    添加文件到仓库"
    echo -e "                              示例: ./file-manager.sh add ./test.mp3"
    echo -e "                              示例: ./file-manager.sh add ./test.mp3 audio/"
    echo -e "  ${GREEN}rm <文件路径>${NC}             删除仓库中的文件"
    echo -e "                              示例: ./file-manager.sh rm test.mp3"
    echo -e "  ${GREEN}ls [目录]${NC}                 列出仓库文件"
    echo -e "                              示例: ./file-manager.sh ls"
    echo -e "                              示例: ./file-manager.sh ls audio/"
    echo -e "  ${GREEN}url <文件路径>${NC}            获取文件的 CDN 直链"
    echo -e "                              示例: ./file-manager.sh url test.mp3"
    echo -e "  ${GREEN}sync${NC}                      同步远程仓库到本地"
    echo -e "  ${GREEN}log${NC}                       查看提交历史"
    echo -e "  ${GREEN}help${NC}                      显示帮助信息"
    echo ""
    echo -e "${YELLOW}CDN 链接格式:${NC}"
    echo "  https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/<文件路径>"
    echo ""
}

# 添加文件
add_file() {
    local source_file="$1"
    local target_path="${2:-}"

    if [ ! -f "$source_file" ]; then
        echo -e "${RED}错误: 文件 '$source_file' 不存在${NC}"
        return 1
    fi

    cd "$REPO_DIR" || return 1

    # 先拉取最新更改
    git pull origin main --quiet 2>/dev/null

    local filename=$(basename "$source_file")
    local dest_file

    if [ -n "$target_path" ]; then
        # 确保目标目录存在
        mkdir -p "$target_path"
        dest_file="$target_path$filename"
    else
        dest_file="$filename"
    fi

    cp "$source_file" "$dest_file"
    git add "$dest_file"
    git commit -m "Add: $filename"
    git push origin main

    echo -e "${GREEN}✓ 文件添加成功!${NC}"
    echo -e "${BLUE}CDN 链接:${NC}"
    echo -e "https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/$dest_file"
}

# 删除文件
remove_file() {
    local file_path="$1"

    if [ -z "$file_path" ]; then
        echo -e "${RED}错误: 请指定要删除的文件路径${NC}"
        return 1
    fi

    cd "$REPO_DIR" || return 1

    # 先拉取最新更改
    git pull origin main --quiet 2>/dev/null

    if [ ! -f "$file_path" ]; then
        echo -e "${RED}错误: 文件 '$file_path' 在仓库中不存在${NC}"
        return 1
    fi

    git rm "$file_path"
    git commit -m "Remove: $file_path"
    git push origin main

    echo -e "${GREEN}✓ 文件删除成功!${NC}"
}

# 列出文件
list_files() {
    local dir="${1:-.}"

    cd "$REPO_DIR" || return 1

    echo -e "${BLUE}仓库文件列表:${NC}"
    echo ""

    if [ "$dir" = "." ]; then
        # 显示树形结构
        find . -type f ! -path "./.git/*" | sed 's|^\./||' | sort
    else
        find "$dir" -type f 2>/dev/null | sed "s|^$dir/||" | sort
    fi
}

# 获取 CDN 链接
get_url() {
    local file_path="$1"

    if [ -z "$file_path" ]; then
        echo -e "${RED}错误: 请指定文件路径${NC}"
        return 1
    fi

    echo -e "${BLUE}CDN 直链:${NC}"
    echo -e "https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/$file_path"
    echo ""
    echo -e "${BLUE}原始链接:${NC}"
    echo -e "https://raw.githubusercontent.com/Daizihan0/public-files/main/$file_path"
}

# 同步仓库
sync_repo() {
    cd "$REPO_DIR" || return 1
    git pull origin main
    echo -e "${GREEN}✓ 同步完成${NC}"
}

# 查看日志
show_log() {
    cd "$REPO_DIR" || return 1
    git log --oneline -10
}

# 主命令处理
case "$1" in
    add)
        add_file "$2" "$3"
        ;;
    rm|remove|del)
        remove_file "$2"
        ;;
    ls|list)
        list_files "$2"
        ;;
    url|link)
        get_url "$2"
        ;;
    sync|pull)
        sync_repo
        ;;
    log|history)
        show_log
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        show_help
        ;;
esac
