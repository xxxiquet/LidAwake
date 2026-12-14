# LidAwake

Keep a MacBook working with the lid closed, even without an external display. Choose when it stays awake and set a battery cutoff from the menu bar.

**[Download LidAwake 1.0 for macOS](https://github.com/xxxiquet/LidAwake/releases/download/v1.0/LidAwake-1.0-macOS-universal.zip)** · [Release and checksum](https://github.com/xxxiquet/LidAwake/releases/tag/v1.0) · [Русский](#русский) · [简体中文](#简体中文)

**macOS 14 or later · Apple Silicon and Intel · English, Russian and Simplified Chinese**

<img src="docs/panel.png" width="280" alt="LidAwake keeps the Mac awake on power, with battery mode off and the threshold at 20 percent">

**Before you download.** This release is ad hoc signed. It has no Apple Developer ID signature or notarization. Gatekeeper rejected it in testing. You can [build from source](#build-from-source) or review [Apple's advice for downloaded apps](https://support.apple.com/en-us/102445). A managed Mac may prevent installation.

## Install

1. Download the ZIP above. In Terminal, run `shasum -a 256 LidAwake-1.0-macOS-universal.zip` from the download folder. Compare the result with [SHA256SUMS.txt](https://github.com/xxxiquet/LidAwake/releases/download/v1.0/SHA256SUMS.txt). A match checks file integrity only.
2. Unzip the file, move **LidAwake.app** to **Applications** and open it. If macOS cannot verify the developer, review the Apple guidance above. Only if you trust the release, use **System Settings → Privacy & Security → Open Anyway** after the first launch attempt. Stop if macOS reports damage or malware.
3. Click the **cup** in the menu bar. Both modes start off. Choose **Plugged in**, **On battery**, or both. macOS requests administrator approval for the helper. Enter credentials only in the macOS dialog.
4. Check for the green dot and **Sleep disabled** before closing the lid. Set **Battery threshold** as needed. The default is 20%. The **…** menu shows the power source, lid state, language, help and quit command.

## What happens when you close the lid?

A checked tile selects a power source. The green dot means macOS reports the system-wide sleep block is active. The block affects the whole Mac, even with the lid open. LidAwake checks for power changes and applies the selected mode. A Mac can stay awake for other reasons when the block is off.

At or below your cutoff on battery, LidAwake turns battery mode off. With the lid closed it also requests sleep. With the lid open you can keep working. You must enable battery mode again manually. The app remembers your language and threshold across launches.

**Keep the Mac on a ventilated surface. Turn both modes off and check sleep status before putting it in a bag.** The app cannot guarantee protection against heat or a drained battery. Test on your particular Mac before relying on it. The undocumented macOS sleep flag can change in future releases.

## Permissions and recovery

LidAwake uses a temporary administrator process to run `pmset -a disablesleep 1` or `0` and, at the battery cutoff, `pmset sleepnow` after rechecking power and lid state. The app talks to the helper through a local Unix socket. It installs no login item, permanent daemon or analytics service. The helper attempts to release its own block on shutdown, disconnection or a 25-second communication timeout. LidAwake refuses to take over an existing block.

An abrupt shutdown can leave sleep disabled. Quit LidAwake and check `pmset -g | grep SleepDisabled`. If it still shows 1, check whether another app needs it. If you intend to restore normal sleep, run `sudo pmset -a disablesleep 0` and verify the value is 0. To uninstall, quit and move the app to Trash.

## Русский

[Скачать ZIP для macOS](https://github.com/xxxiquet/LidAwake/releases/download/v1.0/LidAwake-1.0-macOS-universal.zip) · [Контрольная сумма SHA-256](https://github.com/xxxiquet/LidAwake/releases/download/v1.0/SHA256SUMS.txt)

1. Распакуй архив, перенеси LidAwake в "Программы" и открой. У сборки нет подписи Developer ID и заверения Apple. Если система блокирует запуск, изучи [инструкцию Apple](https://support.apple.com/ru-ru/102445). Можно собрать приложение из исходников.
2. Нажми чашку в строке меню. Выбери "От сети", "От батареи" или оба режима. Подтверди запрос администратора в окне macOS. Зеленая точка означает, что сон отключен. Запрет действует и с открытой крышкой.
3. При достижении порога заряда режим "От батареи" отключится. Если крышка закрыта, приложение отправит Mac команду сна. Порог по умолчанию - 20%. Сменить язык можно через "…" → "Язык".

Перед переноской отключи оба режима и проверь состояние сна. Не клади работающий Mac в сумку. После аварийного выключения запрет сна может сохраниться. Проверка и восстановление описаны в разделе [Permissions and recovery](#permissions-and-recovery).

## 简体中文

[下载 macOS 版](https://github.com/xxxiquet/LidAwake/releases/download/v1.0/LidAwake-1.0-macOS-universal.zip) · [SHA-256 校验值](https://github.com/xxxiquet/LidAwake/releases/download/v1.0/SHA256SUMS.txt)

1. 解压后，将 LidAwake 拖入“应用程序”并打开。此版本没有 Apple Developer ID 签名，也未经过 Apple 公证。如果 macOS 阻止打开，请查看 [Apple 官方说明](https://support.apple.com/zh-cn/102445)，或从源代码构建。
2. 点按菜单栏中的杯子，选择“接通电源”、“使用电池”或两者，然后在 macOS 对话框中授权。绿点表示系统已禁用睡眠，打开上盖时也生效。
3. 使用电池时，电量降到阈值（默认 20%）后，电池模式会关闭。如果上盖已合上，应用还会请求 Mac 进入睡眠。点按“…” → “语言”可切换界面语言。

携带前请关闭两种模式并检查睡眠状态。请勿将运行中的 Mac 放入包内。意外关机后，睡眠可能仍被禁用。请参阅[恢复步骤](#permissions-and-recovery)。

## Build from source

Use a Mac with Apple's Command Line Tools, including Swift and a recent macOS SDK. The release was built with Swift 6.2.1 and SDK 26.1. No third-party packages are required.

```sh
git clone --branch v1.0 https://github.com/xxxiquet/LidAwake.git
cd LidAwake
./build.sh
open build/LidAwake.app
```

The script compiles both architectures, creates an ad hoc signature and runs the policy tests. For a second build, choose a fresh path with `./build.sh build/second/LidAwake.app`.

To run all checks in a logged-in desktop session, use the commands below. The helper test simulates power changes without administrator privileges. The UI test briefly opens the panel.

```sh
bin=build/LidAwake.app/Contents/MacOS/LidAwake
"$bin" --test
"$bin" --test-session
"$bin" --test-menu
```

The release was tested on Apple Silicon running macOS 26.6.2. Intel and macOS 14–15 have not been tested on hardware. Battery cutoff tests use simulated charge levels.

## License

[MIT](LICENSE) © 2026 xxxiquet
