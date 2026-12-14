# LidAwake

Keep your MacBook working with the lid closed, even without an external display. Choose when to stay awake and when to sleep on low battery.

[English](#install) · [Русский](#русский) · [简体中文](#简体中文) · [Homebrew](#homebrew)

<a href="https://github.com/xxxiquet/LidAwake/releases/latest/download/LidAwake.dmg"><img src="docs/download.svg" width="270" alt="Download LidAwake for macOS (DMG)"></a>

**macOS 14+ · Apple Silicon and Intel** · [1.0.1 ZIP](https://github.com/xxxiquet/LidAwake/releases/download/v1.0.1/LidAwake-1.0.1-macOS-universal.zip) · [SHA-256](https://github.com/xxxiquet/LidAwake/releases/download/v1.0.1/SHA256SUMS.txt)

<img src="docs/panel.png" width="280" alt="Plugged in selected, battery mode off, cutoff at 20 percent">

## Install

1. [Download the DMG](https://github.com/xxxiquet/LidAwake/releases/latest/download/LidAwake.dmg), open it and drag **LidAwake** into **Applications**. If using the ZIP, unzip it and move the app there. Quit any older copy first.
2. Open **LidAwake** from **Applications**. The build is ad hoc signed, without an Apple Developer ID signature or notarization. Gatekeeper rejected it in testing. If macOS cannot verify the developer, [read Apple's guidance](https://support.apple.com/en-us/102445). Only if you trust this copy, use **System Settings → Privacy & Security → Open Anyway** after the first launch attempt. Stop if macOS reports damage or malware.
3. Click the **cup** in the menu bar. If the bar is crowded, reopen LidAwake from Applications to show the panel. Choose **Plugged in**, **On battery** or both and approve the macOS administrator prompt. Check the green dot and **Sleep disabled** before closing the lid.

<img src="docs/install.png" width="480" alt="Drag LidAwake to the Applications folder">

**Open at Login** is optional and off by default. Choose **cup → … → Open at Login**. An empty circle means off, a check mark in a circle means on and a dash in a circle means approval is pending. Click again to open Login Items or remove the request. At sign-in only the cup appears. Both power modes start off. The app remembers your language and cutoff.

**Keep the Mac ventilated. Turn both modes off and check sleep status before putting it in a bag.**

### Who needs to do what?

| When | Who and what |
| --- | --- |
| Downloading the DMG or ZIP | You need a compatible Mac. No Homebrew, developer account or personal certificate is required. An administrator may need to approve copying to Applications. |
| First launch | You decide whether to trust the download. Only the publisher can provide a Developer ID signed and notarized release. On a managed Mac, ask IT if installation is restricted. |
| Opening at login | Each user opts in separately. macOS may request approval in Login Items. This works independently of sleep control. |
| Starting sleep control, with any installation method | A Mac administrator authorizes the temporary helper in the macOS dialog. Turning both modes off ends the session. Starting another session requires authorization again. |
| Building locally | You need Apple's Command Line Tools or Xcode with Swift and the macOS SDK. Homebrew is optional. |

<details>
<summary>Battery cutoff, sleep control and recovery</summary>

A selected tile chooses a power source. The green dot reports the system-wide sleep block, which also affects an open MacBook. The app switches automatically when power changes. Other activity can still keep the Mac awake when the block is off.

At or below the battery threshold (default 20%, adjustable from 10% to 50%), battery mode turns off until you select it again. LidAwake requests sleep only on battery with the lid closed. Test your own Mac before relying on it. The undocumented macOS sleep flag can change in future versions.

The temporary helper uses `pmset -a disablesleep 1` or `0` and rechecks power and lid state before `pmset sleepnow`. It communicates over a local Unix socket and attempts to remove its own block on exit, disconnect or a 25-second timeout. There is no permanent helper or analytics service. LidAwake refuses to take over an existing block.

An abrupt shutdown can leave sleep disabled. Quit LidAwake and check `pmset -g | grep SleepDisabled`. If it shows 1, check whether another app needs it. To deliberately restore normal sleep, run `sudo pmset -a disablesleep 0` and verify the value is 0.

</details>

<details>
<summary>Verify, update or uninstall</summary>

In the download folder run `shasum -a 256 LidAwake.dmg` or `shasum -a 256 LidAwake-1.0.1-macOS-universal.zip`. Compare with [SHA256SUMS.txt for 1.0.1](https://github.com/xxxiquet/LidAwake/releases/download/v1.0.1/SHA256SUMS.txt). Use the matching release for other versions. A match checks file integrity only.

Before replacing or removing the app, turn off Open at Login, disable both modes and quit from **…**. Replace the app in Applications or move it to Trash. After updating, reopen the new copy and opt in again if desired. For a Homebrew installation use the uninstall command below.

</details>

## Русский

[Скачать DMG](https://github.com/xxxiquet/LidAwake/releases/latest/download/LidAwake.dmg) · [Установка через Homebrew](#homebrew) · [Скачать ZIP и сверить контрольную сумму](https://github.com/xxxiquet/LidAwake/releases/tag/v1.0.1)

1. Открой DMG, перетащи LidAwake в "Программы" и запусти оттуда. Для копирования могут понадобиться права администратора. Покупать сертификат и устанавливать Homebrew не нужно.
2. У сборки нет подписи Developer ID и заверения Apple. Если macOS не может проверить разработчика, прочитай [инструкцию Apple](https://support.apple.com/ru-ru/102445). Только если доверяешь файлу, после первой попытки запуска разреши открытие в разделе "Конфиденциальность и безопасность". При предупреждении о повреждении или вредоносном ПО остановись. На рабочем Mac обратись к администратору.
3. Если чашку не видно, снова открой LidAwake из "Программ". В панели выбери "От сети", "От батареи" или оба режима. Администратор подтверждает запрос в окне macOS в начале каждого сеанса. Выключение обоих режимов завершает сеанс. Зеленая точка означает, что сон отключен, в том числе с открытой крышкой.

**Автозапуск** включается через чашку → "…" → "Запускать при входе". По умолчанию он выключен. Пустой круг означает, что автозапуск выключен, а галочка в круге - что он включен. Если видишь черту в круге, нажми еще раз, чтобы открыть настройки macOS и дать разрешение или отменить запрос. При входе появится только чашка. Оба режима останутся выключенными.

Порог заряда можно менять от 10 до 50%. При достижении порога (по умолчанию 20%) режим "От батареи" выключится. Команда сна поступит только при закрытой крышке и питании от батареи. Язык и порог сохраняются.

Перед переноской отключи оба режима и проверь состояние сна. Не клади работающий Mac в сумку. После сбоя выйди из приложения и проверь `pmset -g | grep SleepDisabled`. Если видишь 1, выясни, какое приложение запрещает сон. Для восстановления обычного сна выполни `sudo pmset -a disablesleep 0` и проверь, что стало 0.

## 简体中文

[下载 DMG](https://github.com/xxxiquet/LidAwake/releases/latest/download/LidAwake.dmg) · [通过 Homebrew 安装](#homebrew) · [下载 ZIP 和校验值](https://github.com/xxxiquet/LidAwake/releases/tag/v1.0.1)

1. 打开 DMG，将 LidAwake 拖入“应用程序”，然后从该文件夹启动。复制时可能需要管理员授权。无需购买证书或安装 Homebrew。
2. 此版本没有 Apple Developer ID 签名，也未经过 Apple 公证。如果 macOS 无法验证开发者，请先阅读 [Apple 官方说明](https://support.apple.com/zh-cn/102445)。仅在信任该文件时，才在首次尝试打开后前往“系统设置”→“隐私与安全性”允许打开。如系统提示文件已损坏或有恶意软件，请停止操作。受管理的 Mac 请联系管理员。
3. 点按菜单栏的杯子。如果看不到图标，请从“应用程序”重新打开 LidAwake。在面板中选择“接通电源”、“使用电池”或两者。每次开始控制睡眠时，管理员都需在 macOS 对话框中授权。关闭两种模式即结束本次会话。绿点表示系统已禁用睡眠，打开上盖时也生效。

**登录时打开**默认关闭。点按杯子 → “…” → “登录时打开”。空心圆表示已关闭，圆圈内的勾号表示已启用，圆圈内的横线表示需要批准。再次点按可前往系统设置批准或移除登录项。登录后只显示杯子图标，两种模式均关闭。

使用电池时，电量达到阈值（默认 20%，可调范围 10% 至 50%）后，电池模式会关闭。仅在使用电池且上盖已合上时才会请求睡眠。应用会记住语言和阈值。携带前请关闭两种模式并检查睡眠状态。请勿将运行中的 Mac 放入包内。

## Homebrew

<details>
<summary>Install Homebrew and build LidAwake locally · Установка Homebrew и рецепт LidAwake · 安装 Homebrew 并在本机构建</summary>

Optional local formula for 1.0.1. Use a [supported Mac](https://docs.brew.sh/Installation) with current Apple Command Line Tools. The commands create a [local collection of recipes](https://docs.brew.sh/Manpage#tap-new-options-userrepo) on your Mac. No GitHub account is needed. This installation path has not been tested end to end.

Если Homebrew уже установлен, переходи к шагу 3. Для сборки нужны инструменты Apple. Рецепт создается только на твоем Mac. Запуск из Терминала командой `lidawake`. Для установки в "Программы" проще использовать DMG.

如果已安装 Homebrew，请跳到第 3 步。构建需要 Apple 命令行工具。配方仅保存在本机。在终端运行 `lidawake` 即可启动。如需安装到“应用程序”，建议使用 DMG。

**1. Apple tools / Инструменты Apple / Apple 命令行工具**

Skip if installed. Otherwise complete the macOS prompt before continuing.

```sh
xcode-select --install
```

**2. [Install Homebrew](https://brew.sh/) / Установка Homebrew / 安装 Homebrew**

The installer may request administrator approval.

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Follow the installer's **Next steps** for your shell, then verify. Выполни команды из раздела **Next steps** установщика и проверь версию. 按照安装程序的 **Next steps** 操作，然后检查版本。

```sh
brew --version
```

**3. Local recipe / Локальный рецепт LidAwake / 本地配方**

Run the block once. It downloads the pinned source, checks its SHA-256 and builds both architectures. Homebrew manages the app in its own directory.

```sh
(
  set -eu
  set -C
  brew tap-new --no-git local/lidawake
  tap="$(brew --repository local/lidawake)"
  test -n "$tap" && test -d "$tap" || exit 1
  mkdir -p "$tap/Formula"
  cat > "$tap/Formula/lidawake.rb" <<'RUBY'
class Lidawake < Formula
  desc "Keep a MacBook awake with the lid closed"
  homepage "https://github.com/xxxiquet/LidAwake"
  url "https://github.com/xxxiquet/LidAwake/archive/d9d24d117827e9baa5a0ff46a9b275e78a16c6bf.tar.gz"
  version "1.0.1"
  sha256 "190bdfd6820298c2120efbc3703a010a0f22fcb8c69bc3db663980a20d3101ae"
  license "MIT"
  revision 2

  depends_on :macos

  def install
    ENV["CLANG_MODULE_CACHE_PATH"] = (buildpath/"module-cache").to_s
    system "/bin/bash", "build.sh"
    prefix.install "build/LidAwake.app"
    (bin/"lidawake").write <<~EOS
      #!/bin/sh
      exec /usr/bin/open "#{opt_prefix}/LidAwake.app"
    EOS
  end

  test do
    system "#{prefix}/LidAwake.app/Contents/MacOS/LidAwake", "--test"
  end
end
RUBY
  brew install --formula local/lidawake/lidawake
)
```

**4. Launch / Запуск / 启动**

```sh
lidawake
```

**Uninstall after quitting / Удаление после выхода / 退出后卸载**

```sh
brew uninstall local/lidawake/lidawake
```

</details>

## Build from source

<details>
<summary>Build without Homebrew and run tests</summary>

Use a Mac with Apple's Command Line Tools, including Swift and a recent macOS SDK. No third-party packages are required.

```sh
git clone --branch v1.0.1 https://github.com/xxxiquet/LidAwake.git
cd LidAwake
./build.sh
open build/LidAwake.app
```

The script compiles both architectures, creates an ad hoc signature and runs the offline tests. For another build, specify a fresh path with `./build.sh build/second/LidAwake.app`.

To run all checks in a logged-in desktop session, quit the app first. The menu test briefly opens the panel and reads the real login status without changing it.

```sh
bin=build/LidAwake.app/Contents/MacOS/LidAwake
"$bin" --test
"$bin" --test-session
"$bin" --test-menu
```

Built with Swift 6.2.1 and tested on Apple Silicon running macOS 26.6.2. Intel and macOS 14–15 have not been tested on hardware. Battery changes, helper actions and login registration are simulated in the tests. A full logout and login has not been tested.

</details>

## License

[MIT](LICENSE) © 2026 xxxiquet
