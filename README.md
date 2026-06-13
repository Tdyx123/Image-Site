# Image Gallery

一个基于 GitHub Pages 的静态图片展示网站。

网站会读取 `images/` 目录下的图片，并通过 `update-index.ps1` 自动生成 `index.html`。页面采用三列图片瀑布式展示，支持点击图片放大预览。

## 功能特性

* 使用 GitHub Pages 部署
* 纯静态页面，无后端依赖
* 图片统一存放在 `images/` 目录
* 通过 PowerShell 脚本自动生成 `index.html`
* 桌面端一行展示 3 张图片
* 支持点击图片放大
* 支持按 `Esc` 关闭预览
* 支持点击背景或右上角按钮关闭预览
* 移动端自适应显示

## 目录结构

```text
Image-Site/
├── index.html              # 自动生成的页面文件
├── update-index.ps1        # 生成 index.html 的 PowerShell 脚本
├── README.md
└── images/
    ├── 001.jpg
    ├── 002.jpg
    ├── 003.jpg
    └── ...
```

## 支持的图片格式

脚本默认支持以下格式：

```text
.jpg
.jpeg
.png
.gif
.webp
.avif
```

## 使用方法

### 1. 添加图片

把图片放入 `images/` 目录中。

建议文件名使用英文、小写、数字或短横线，例如：

```text
001.jpg
tokyo-street.jpg
portrait-01.webp
```

不建议使用中文、空格或特殊符号作为文件名。

### 2. 生成首页

在仓库根目录运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\update-index.ps1
```

如果使用 PowerShell 7，也可以运行：

```powershell
pwsh -File .\update-index.ps1
```

脚本会自动扫描 `images/` 目录，并重新生成 `index.html`。

### 3. 提交到 GitHub

```bash
git add .
git commit -m "update image gallery"
git push
```

## GitHub Pages 部署

进入 GitHub 仓库页面：

```text
Settings -> Pages
```

选择：

```text
Source: Deploy from a branch
Branch: main
Folder: /root
```

保存后，等待 GitHub Pages 构建完成。

网站地址一般为：

```text
https://yourname.github.io/Image-Site/
```

图片直链格式一般为：

```text
https://yourname.github.io/Image-Site/images/001.jpg
```

## 更新图片

每次新增、删除或重命名图片后，都需要重新运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\update-index.ps1
```

然后提交更新：

```bash
git add .
git commit -m "update images"
git push
```

## 页面说明

桌面端默认布局：

```text
一行 3 张图片
```

移动端默认布局：

```text
屏幕较窄时一行 2 张或 1 张
```

点击任意图片后，会进入大图预览模式。

关闭方式：

```text
按 Esc
点击右上角 ×
点击黑色背景区域
```

## 注意事项

* `index.html` 是由脚本自动生成的，不建议手动修改。
* 如果需要修改页面样式，建议修改 `update-index.ps1` 中的 HTML 模板。
* GitHub Pages 更适合轻量静态网站，不建议作为大规模图床或高流量 CDN 使用。
* 图片过大可能会导致页面加载变慢，建议上传前压缩图片。
* 文件路径大小写需要保持一致，尤其是在 GitHub Pages 上。

## 推荐工作流

```text
1. 把新图片放入 images/
2. 运行 update-index.ps1
3. 本地打开 index.html 检查效果
4. git add .
5. git commit -m "update image gallery"
6. git push
7. 访问 GitHub Pages 网站查看结果
```

## License

This project is for personal image gallery hosting.
You may add a license if needed.
