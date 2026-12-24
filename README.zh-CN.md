[English](README.md) | **简体中文**

# aetherfox

Aether 配色的 Firefox 界面定制（userChrome / userContent / fx-autoconfig 脚本）。

![aetherfox 截图](assets/screenshot.png)

## 说明

- `chrome/userContent.css` 会修改网页内容样式（Google、Bilibili、GitHub、Firefox 设置页（about:preferences）、Tabliss 等的透明背景、毛玻璃和配色覆盖），需要重启 Firefox 生效；其中的 Aether 配色通过 `@import "aether-web-generated.css"` 动态同步，方案变化后重启 Firefox 刷新生效。
- 全透明效果需要安装 Tabliss、将其设为新标签页，并把 Tabliss 背景设为 **Colour Gradient**（透明规则会把 Gradient 图层设为透明）；Tabliss 扩展 UUID 会自动从 profile 的 `extensions.webextensions.uuids` 偏好读取，并由 `aether-sync.uc.mjs` 写入 `aether-web-generated.css`。
- 页面透明依赖 `user.js` 中的 `browser.tabs.allow_transparent_browser=true` 才能显示窗口背景。

## 目录

- `chrome/userChrome.css`：Firefox 界面样式（浮动地址栏、模糊、工具提示、配色变量等）
- `chrome/userContent.css`：网页透明与配色规则（Google、Bilibili、GitHub、Tabliss 等）
- `chrome/JS/aether-sync.uc.mjs`：读取 Aether 配色/透明度并生成 `aether-generated.css` 与 `aether-web-generated.css`
- `chrome/JS/urlbar-animation.uc.mjs`：地址栏与结果列表展开动画同步
- `chrome/aether-generated.css`：Firefox 界面配色，由 `aether-sync.uc.mjs` 自动生成，可覆盖
- `chrome/aether-web-generated.css`：网页内容配色变量和 Tabliss UUID 规则，由 `aether-sync.uc.mjs` 自动生成，由 `userContent.css` 引入
- `chrome/utils/`：fx-autoconfig（MrOtherGuy/fx-autoconfig）
- `user.js`：启动首选项（包含 fx-autoconfig、IME、透明页面和性能项）
- `system/firefox/`：fx-autoconfig 的系统级加载文件
- `install.sh`：一键安装脚本

## 部署

一键安装（需要时会通过 sudo 写入系统级 fx-autoconfig 文件）：

```sh
cd /path/to/aetherfox
./install.sh
```

`install.sh` 会从 `profiles.ini` 自动识别默认 Firefox profile；指定其他 profile：

```sh
FIREFOX_PROFILE=/path/to/profile ./install.sh
```

手动步骤：

目标 profile（示例，替换为自己的 profile 目录）：

```
~/.config/mozilla/firefox/<profile>/
~/.mozilla/firefox/<profile>/
```

同步定制文件：

```sh
PROFILE="/path/to/profile"
rsync -a chrome/ "$PROFILE/chrome/"
cp -a user.js "$PROFILE/user.js"
```

系统级 fx-autoconfig 文件（需要 root）：

```sh
sudo cp system/firefox/config.js /usr/lib/firefox/config.js
sudo cp system/firefox/defaults/pref/config-prefs.js /usr/lib/firefox/defaults/pref/config-prefs.js
```

修改后重启 Firefox 生效（`userChrome.css` 可热重载）。

## 运行依赖

- Aether 状态文件：
  - `~/.local/state/aether/scheme.json`
  - `~/.config/aether/shell.json`
- `aether-sync.uc.mjs` 每 2 秒轮询上述文件（先用 `IOUtils.stat()` 比较 mtime/size，有变化才读取内容）并重写 `chrome/aether-generated.css` 与 `chrome/aether-web-generated.css`
- 工具提示和地址栏模糊依赖 Firefox 161 + fx-autoconfig；`#urlbar[open]` 高度按 48px 硬编码（`userChrome.css` 与 `urlbar-animation.uc.mjs` 需同步）
