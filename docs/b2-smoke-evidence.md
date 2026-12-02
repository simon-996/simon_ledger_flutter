# 附录 B.2 冒烟记录（模拟器 + 物理真机）

> 记录日期：2026-12-01（模拟器）/ 2026-12-02（物理真机补充）
>
> 结论级别：**模拟器核心链路通过；物理 Android 真机 R5.1–R5.6 通过，R5.7 文字/语音通过，OCR 受生产凭据阻断。**

## 环境

- 设备：`sdk_gphone64_x86_64` Android 16（API 36），模拟器 `emulator-5554`。
- API：本机 `http://127.0.0.1:18080`，模拟器通过 `http://10.0.2.2:18080` 访问。
- MySQL：`127.0.0.1:13306/simon_ledger`；Redis：`127.0.0.1:16379`。
- 客户端：debug APK，包名 `com.simon.ledger`，`API_BASE_URL=http://10.0.2.2:18080`。
- 账号：
  - A：`smoke-a@example.com`（冒烟甲，账本群主）
  - B：`smoke-b@example.com`（冒烟乙，账本编辑者）
- 测试账本：`Tokyo 5 Days`（CNY），UUID `fa3c8128907740349dd8231eaa6d66e9`，3 名参与人。

## 已验证链路

1. **建账与共享**：A 登录后新建云端账本，生成邀请码 `JB6KR3S6`，邀请弹窗可拉起 Android 系统分享面板。
2. **邀请与认领**：B 通过 `https://ledger.simon996.com/invite/JB6KR3S6` 打开邀请页，可将已有手动参与人认领为账号 B；认领后账本为 3 人。
3. **多人记账**：
   - 211 CNY 交通支出，个人垫付，付款人为原 Friend B；
   - 300 CNY 餐饮支出，共同支出，3 人全部参与并均摊；
   - API 确认第二笔 `personShares` 为 3 人，统计总支出 `CNY 511.00`、共 2 条流水。
4. **计算器**：金额键盘输入 `120+45.5*2`，实时预览 `= 211.00`。
5. **共享分类**：B 作为编辑者在「管理自定义分类」新增 `Ramen`、`Sushi`，保存后 API 账本 `customCategories.expense` 依次变为 `["Ramen"]`、`["Ramen","Sushi"]`，`version` 从 1 升至 3；A 重新登录可拉取。
6. **统计与结算**：统计页显示餐饮 300 / 交通 211；代付结算显示「冒烟甲 → 冒烟乙 CNY 111.00」。
7. **结清**：点击「已结清」并确认 111.00 后，服务端生成 `type=2` 流水，界面显示已结清，总支出仍为 `CNY 511.00`。
8. **CSV**：导出 `Tokyo 5 Days_流水_20261201_0752.csv`（483 B，UTF-8 BOM），表头与 2 条流水正确，中文无乱码。
9. **长图**：生成 `SimonLedger_1796111628430_p1of1.png`（104,065 B），包含结余、总收入/支出、人员结余、最少转账清单和流水明细，可直接保存到相册。
10. **深色模式**：已通过 `dark_theme_layout_test.dart` 截图巡检分类管理弹层、添加分类对话框、统计、账本详情、记账和外观设置页。

## 冒烟中发现并修复的问题

| 问题 | 现象 | 修复 |
| --- | --- | --- |
| 编辑者修改共享分类被拒 | `PUT /api/ledgers/{uuid}` 返回 403 | 仅允许非群主在名称、币种、汇率均未变化时更新 `customCategories`，仍参与版本乐观锁 |
| 结清流水使用账号 UUID | 点击「已结清」后本地显示「失败」，API 返回「参与人不存在」 | 统计按账号 UUID 聚合后，写入流水前映射回账本参与人 UUID |
| 结清弹窗控制器提前释放 | 关闭弹窗时触发 `TextEditingController was used after being disposed` | 延迟到弹窗退场动画结束后再释放 |
| API 无法启动 | `CurrencyReferenceService` 多构造器导致 `No default constructor found` | 为 public 构造器补 `@Autowired` |
| Web 入口缓存旧版本 | `index.html` / Flutter 入口文件被缓存 30 天 | Nginx 对四个入口文件设置 `no-store` |
| 伪造转发 IP | 限流与后台审计无条件信任 `X-Forwarded-For` 首值 | 新增可配置可信代理解析器 |

## 未覆盖 / 阻塞项

- **OCR 仍需专用腾讯云凭据**：生产与本地均无 `TENCENT_OCR_SECRET_ID/KEY`，现有 ASR 凭据调用 `GeneralAccurateOCR` / `GeneralBasicOCR` 均返回 `AuthFailure.UnauthorizedOperation`。App 已正确显示「服务暂时不可用，图片未保存」，但 OCR 成功链路不能打勾。
- **R6 未执行**：生产数据库备份、008–011 校验、API/Admin/Web 部署与最终线上 APK 回归均未开始；R5 完成前不操作生产。
- 真实生产域名/证书/反向代理联调待 R6；Admin 在 1028px 视口下用户列表有响应式挤压缺陷（不影响数据）。
- 语音测试使用 PC 扬声器外放 TTS 作为音源，已证明 App PCM 22050 采集、上传、服务端重采样和腾讯 ASR 全链路成功；未覆盖真人近距离口述，但比模拟器录音更接近真机路径。

## R5 物理真机补充记录（2026-12-02）

- 设备：Xiaomi 17 Pro（`25098PN5AC`），Android 17 / API 37，serial `a46f435c`；主屏 1220×2656，density 520，另有后置小屏 904×572。
- 包：`flutter build apk --release` 全量通用包（不拆 ABI），R5 联调包通过 `adb reverse tcp:18080 tcp:18080` 访问本机 API。
- 系统设置：字体 `1.15`、深色/浅色、大字体均已覆盖；截图必须指定主屏 display id `4630946949513469331`，否则会误抓副屏。

已通过：

- **R5.1 字体与布局**：账本详情、统计页币种分段按钮在正常字体和 `1.15` 下完整显示 `CNY / JPY / HKD`，无「¥ C...」截断；长标题、底栏和退出登录无遮挡。
- **R5.2 深色模式**：深色 + `1.15` 巡检账本列表、详情、统计、记账，文字/背景对比和状态栏图标正常。
- **R5.3 多币种/汇率/非均摊**：JPY 账本参考汇率成功，HKD 可用；EXACT 600/400 与 EQUAL 多人分摊保存后总支出、人员结余分毫不差。
- **R5.4 断网同步**：飞行模式记一笔立即保存并显示待同步，关闭飞行模式自动同步，另一设备刷新可见。
- **R5.5 成员治理**：viewer 无编辑入口，API 直接记账返回 403；移除成员后旧邀请码立即失效；群主转让后原群主可退出，账本成员与角色正确。
- **R5.6 冲突中心**：双端离线同时把同一笔流水改成 11/12，恢复联网触发 409；冲突中心显示本机/多端差异，选择「使用多端版本」后列表与统计刷新正确。
- **R5.7 文字与语音**：文字长句成功生成草稿；录音改为 PCM16 22050、`application/octet-stream` + `sampleRate=22050`，服务端重采样到 16000 后真机录音转写成功，并生成 AI 草稿（重复草稿已跳过，未入账）。
- **R5.7 后台**：AI 白名单、今日用量、全局熔断开关均验证；熔断时 App 显示「AI 记账临时维护中」，关闭后恢复。

未通过：

- **R5.7 OCR**：生产 `secrets/api.env` 只有 `DEEPSEEK_API_KEY`、`TENCENT_ASR_SECRET_ID`、`TENCENT_ASR_SECRET_KEY`，无 OCR 专用凭据；用现有 ASR 凭据调用腾讯云 `GeneralAccurateOCR` 与 `GeneralBasicOCR` 均返回 `AuthFailure.UnauthorizedOperation`。App 已正确提示「服务暂时不可用，图片未保存」，但 OCR 成功入草稿无法验收。需要在腾讯云给现有子账号开通 OCR 权限，或提供 `TENCENT_OCR_SECRET_ID/KEY`。

测试结果：`flutter analyze` 无问题；`flutter test` 592 项通过；`mvn test` 全绿。


## 判定

核心共享记账、邀请认领、统计、结算、结清、CSV、长图、共享分类与深色主题在模拟器通过；物理真机 R5.1–R5.6 与 R5.7 文字/语音/后台通过。OCR 和生产部署仍是阻断项，R6 未开始，不能把本记录当作上线完成证明。
