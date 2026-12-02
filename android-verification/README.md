# Simon Ledger Android 验证记录

- 日期：2026-11-29（模拟器）/ 2026-12-02（物理真机）
- 设备：Android Emulator `sdk_gphone64_x86_64`，Android 16（API 36），1080×2400；Xiaomi 17 Pro（`25098PN5AC`），Android 17 / API 37，1220×2656
- 构建：`flutter build apk --release` 全量通用包（不拆 ABI）
- 状态：模拟器验证完成；物理真机 R5.1–R5.7 和最终正式全量 APK 验证通过

## 本轮发现并修复

1. **新用户引导页文字叠影**
   - 原因：引导页使用透明 `Scaffold`，下层空状态的“先创建一本账 / 创建第一本账本”透出来，与引导标题、按钮叠在一起。
   - 修复：`onboarding_flow.dart` 改为 `AppPalette.background` 不透明背景。
   - 结果：引导页恢复为单层清晰布局。

2. **账本详情页状态栏图标发白**
   - 原因：全局 `AppBarTheme` 使用透明背景，Android 推断为浅色状态栏图标，在浅色玻璃页面上几乎不可见。
   - 修复：`app_theme.dart` 显式设置 `systemOverlayStyle: SystemUiOverlayStyle.dark`。
   - 结果：账本详情页时间、信号、电量恢复深色可读。

## 已验证

- 安装、冷启动、跳过引导、空状态进入。
- 新建账本 `AndroidTest`（CNY，本机账本）。
- 记一笔支出 `12.34`，分类餐饮，保存成功，最近记录出现。
- 统计页总支出、记录数、平均金额、每日趋势随流水更新。
- 账本详情页结余、人员结余、流水明细正常。
- 账户页登录表单、邮箱输入、键盘弹出正常。
- 记账页金额键盘、保存胶囊、底部安全区正常。
- 记账页下滑保存底栏收起，上滑回弹。
- 统计页滚动时底栏收起，回滚后回弹。
- 横屏宽屏布局出现左侧玻璃侧栏，四 Tab 可切换。
- `flutter analyze --no-fatal-infos`：`No issues found!`
- `flutter test`：`501 tests passed!`
- 模拟器冷启动耗时：debug 约 9.0s，profile 约 5.6s；该数据受 x86 模拟器和调试/分析构建影响，不代表真机 release 表现。

## 截图

- `01-onboarding.png`：修复后的引导页
- `02-bookkeeping-keyboard.png`：记账页键盘与保存胶囊
- `03-tabbar-hidden.png`：下滑后底栏收起
- `04-statistics.png`：统计页
- `05-ledger-detail.png`：账本详情页（状态栏图标已修复）
- `06-wide-sidebar.png`：横屏玻璃侧栏
- `07-ai-minority-option.png`：AI 记账页「小众语言」复选框与感叹号信息按钮
- `08-ai-minority-info.png`：小众语言信息弹窗（语种列表与耗时提示）
- `09-ai-ocr-cn.png`：默认中英文 OCR 真机结果 `JPY 46`
- `10-ai-ocr-thai.png`：勾选小众语言后的泰语小票结果 `THB 450`
- `11-ai-minority-persist.png`：强制停止重启后复选框仍保持勾选

## R5 物理真机结果（2026-12-02）

- 设备：Xiaomi 17 Pro（`25098PN5AC`），Android 17 / API 37，serial `a46f435c`，主屏 1220×2656、density 520；另有后置小屏 904×572。
- 截图必须指定主屏 display id `4630946949513469331`，否则会随机抓到副屏；普通 USB 调试不足以注入点击，需开启 HyperOS「USB 安装」+「USB 调试（安全设置）」。
- R5.1 字体：正常与系统字体 `1.15` 下，账本详情、统计页币种按钮完整显示 `CNY / JPY / HKD`，无截断；长标题、底栏、退出登录无遮挡。
- R5.2 深色：深色 + `1.15` 巡检账本列表、详情、统计、记账，对比度与状态栏图标正常。
- R5.3 多币种：JPY 账本参考汇率、HKD 加入、EXACT 600/400 非均摊通过。
- R5.4 断网同步：飞行模式保存并显示待同步，恢复网络后自动同步，另一设备可见。
- R5.5 成员治理：viewer 无编辑入口且 API 403；移除成员旧邀请失效；群主转让后原群主退出成功。
- R5.6 冲突：双端离线修改 11/12，联网触发 409，冲突中心选择多端版本后列表和统计刷新正确。
- R5.7 AI：文字长句出草稿；PCM16 22050 真机录音经服务端重采样到 16000 后转写成功；白名单、用量、全局熔断通过。小票 OCR 在最新 `master` 包上完成真机验收：默认只识别中英文时，中文小票返回 `JPY 46` / 餐饮 / 备注「晚餐小票，牛肉面38.00与可乐8.00，合计46.00」；勾选「小众语言」后，泰语小票返回 `THB 450.00` / 餐饮 / 泰文备注，不再出现 30 秒超时。感叹号信息弹窗可查看 100+ 语种与耗时提示；强制停止并重启 App 后复选框仍保持勾选。
- R5.7 真机截图：`07-ai-minority-option.png`、`08-ai-minority-info.png`、`09-ai-ocr-cn.png`、`10-ai-ocr-thai.png`、`11-ai-minority-persist.png`。测试包为 `master` 最新代码构建的 arm64 测试包（71,055,711 B，构建时间 2026-12-02 14:14:19），安装包内置本地 API 地址，仅用于验收，不用于发布。
- 测试：`flutter analyze` 无问题，`flutter test` 605 项通过，`mvn test` 684 项通过（18 跳过）。

## 正式包回归（2026-12-02）

- Flutter `master` `8d0cbe0` 执行 `flutter build apk --release`，未传 `API_BASE_URL`，未拆 ABI。包名 `com.simon.ledger`，版本 `2.1.0+12`，71,055,711 B，文件 SHA-256 `D33C0982B3F7B7DB6317264DCEBA62F63AD9D2B141F716A65088980A019AB75D`。 `apksigner` 验证通过，证书指纹 `01:C5:65:67:0C:D3:09:FA:59:A5:F5:75:41:63:96:4F:3A:08:E1:E6:1C:45:E4:6D:A5:44:CE:96:1D:F4:19:08` 与 `web/.well-known/assetlinks.json` 一致。三 ABI 的 `libapp.so` 各含生产地址一次，本地测试地址零次。
- 修复深色操作图标和窄屏币种按钮后，`flutter analyze --no-fatal-infos` 无问题，`flutter test` 659 项通过。
- 设备 Xiaomi 17 Pro（`a46f435c`），深色、字体 `1.15`，用 `wm size 1040x2264` 在 520 dpi 下模拟 320 dp 窄屏。正式包离线复测记账、账本列表、详情、统计、待核对与退出登录弹窗。币种选择器完整显示 CNY / JPY / HKD / THB，窄屏记账币种按钮无溢出，深色操作图标可读。AI 复选框与信息弹窗用同一源码树的 arm64 测试包和本机授权桩验证，覆盖原始宽度与 320 dp，弹窗正文和关闭按钮完整，复选框可切换。沿用已记录的 R5.7 OCR 服务实测。
- 截图保存在发版工作区的 `android-verification/`。`12`–`18` 为修复前，`19`–`23`、`29`–`35` 为修复后的正式包，`24`–`28` 为同源 AI 视觉联调包。截图使用 `adb -s a46f435c exec-out screencap -d 4630946949513469331 -p`。
- 已装回正式包、退出临时账号、停止本机授权桩、移除 USB 转发，并恢复屏幕尺寸、字体、深色、息屏/常亮及飞行模式。本轮视觉验证未使用 AI Key。正式包线上联调留在 R6。

## 尚未覆盖
- 玻璃模糊/Impeller 未做仪器化帧率与发热测量，只完成人工滑动可用性巡检。
- 生产环境部署、域名/证书/反向代理和最终线上 APK 回归均未执行。
