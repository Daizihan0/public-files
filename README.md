# Public Files Repository

公开文件托管仓库，使用 jsDelivr CDN 加速访问。

## CDN 访问格式

```
https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/<文件路径>
```

## 管理工具

### Windows
```batch
# 添加文件
file-manager.bat add 文件路径 [目标目录]

# 删除文件
file-manager.bat rm 文件路径

# 列出文件
file-manager.bat ls

# 获取 CDN 链接
file-manager.bat url 文件路径

# 同步仓库
file-manager.bat sync

# 查看历史
file-manager.bat log
```

### Linux/Mac
```bash
# 添加文件
./file-manager.sh add 文件路径 [目标目录]

# 其他命令同 Windows
```

## 示例

```bash
# 添加一个音频文件
file-manager.bat add music.mp3 audio/

# 获取 CDN 链接
# https://cdn.jsdelivr.net/gh/Daizihan0/public-files@main/audio/music.mp3
```
