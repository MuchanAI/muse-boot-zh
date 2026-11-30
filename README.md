# Muse开机小团子：10秒开机动画，小团子先跟你说你好

给 Muse 做的 macOS 原生开机动画。每次登录、每次打开 Muse，小团子就会在自己的窗口里蹦出来，说一句 "Hello, I'm Muse."，然后淡出，把焦点交给 Muse 自己。

不走浏览器，不开 QuickTime，不开任何外接播放器。就是一个独立的小 App，播一段视频，再把你交给 Muse。

> English version: [muse-boot](https://github.com/MuchanAI/muse-boot)

## 长什么样

- 无边框窗口，16:9，最大 1280×720，居中显示，黑底。
- 小团子动画（`media/muse-boot.mp4`，10 秒），里面已经嵌了一句暖声问候。
- 按 `Esc`、`Command+.` 或右上角「跳过 · Esc」可立即跳过；`Command+Q` 退出启动器。
- 动画播的同时在后台打开 Muse；Muse 起得慢时，视频会在 8.5 秒处暂停等它，起来了继续播完，淡出（0.95 秒）交接，把键盘焦点交给 Muse。

## 需要什么

- Apple Silicon Mac，macOS 13 或更新。
- Xcode Command Line Tools（须有 `swiftc`，没有就跑 `xcode-select --install`）。
- 已装 Muse 桌面客户端（`/Applications/Muse.app`，应用标识 `com.meta.endo`）。

## 编译

```sh
./scripts/build-macos.sh
```

产物：`build/macos/Muse Boot.app`，双击就能单独跑。

不想敲命令？双击 `scripts/build-macos.command`，它会在终端里帮你编好。

编好后拷到应用程序文件夹：

```sh
cp -R "build/macos/Muse Boot.app" ~/Applications/
```

## 接线（登录播一次、每次打开 Muse 播一次）

**登录时播**——新建 `~/Library/LaunchAgents/com.museboot.plist`：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.museboot</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/open</string>
    <string>-a</string>
    <string>/Users/你的用户名/Applications/Muse Boot.app</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>LimitLoadToSessionType</key>
  <array>
    <string>Aqua</string>
  </array>
</dict>
</plist>
```

加载一次（加载时会立即播一次作证明）：

```sh
launchctl load ~/Library/LaunchAgents/com.museboot.plist
```

**每次打开 Muse 都播**——监测 Muse 启动，起来了就打开启动器。极简监测器（`watch-muse.sh`）：

```sh
#!/bin/sh
APP="$HOME/Applications/Muse Boot.app"
muse_running() { pgrep -xq "Muse" || pgrep -fq "Muse\.app"; }
if muse_running; then prev="on"; else prev="off"; fi
while true; do
  if muse_running; then cur="on"; else cur="off"; fi
  if [ "$cur" = "on" ] && [ "$prev" != "on" ]; then
    /usr/bin/open -a "$APP" >/dev/null 2>&1 &
  fi
  prev="$cur"
  sleep 2
done
```

用一个带 `KeepAlive` 的 `LaunchAgent` 跑它，重启也不掉。

## 自己改

- **换视频**：把 `media/muse-boot.mp4` 换成任意约 10 秒、带音频轨的 mp4，重新编一次。视频会打进 App 里。
- **换声音**：问候语嵌在视频的音轨里。自己重新渲染一段视频、配上喜欢的声音，替换文件即可。
- **换目标应用**：在 `src/macos/main.swift` 里改 `targetID` 为那个应用的标识；视频长于或短于 10 秒时，顺手调一下等待点（8.5 秒）。
- **不等了**：目标应用起得快的话，把等待点调小或删掉。

## 怎么实现的

`src/macos/main.swift` 是一个很小的 Swift AppKit + AVFoundation 程序（零依赖）：

- `MovieWindow`——无边框悬浮窗口，按 Esc 跳过。
- `Launcher`——用 `AVPlayer` 播内置视频，用 `NSWorkspace` 在后台打开目标应用；目标没起来时在视频末尾暂停等它，再淡出、把目标应用激活。
- `PlaybackProgressWatchdog`——媒体卡住了就跳过动画，不一直挡着。
- `icon.swift`——编译时画出 🪭 扇子图标。
- App 用 ad-hoc 签名（`codesign --sign -`）。首次打开系统可能会问，右键点打开即可。

## 致谢

基于 [dragon-codex-boot](https://github.com/yushua0808-cpu/dragon-codex-boot)（MIT）——同一个独立启动器的思路，为 Muse 重做：新的小团子、新的声音、10 秒视频。见 `LICENSE`（MIT）。

## 协议

MIT。见 [LICENSE](LICENSE)。
