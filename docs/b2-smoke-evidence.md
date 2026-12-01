# 附录 B.2 冒烟记录（模拟器替代）

> 记录日期：2026-12-01  
> 结论级别：**模拟器替代冒烟通过核心链路，不能替代物理 Android 真机验收。**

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

- **物理 Android 真机未执行**：本机 `flutter devices` 与 `adb devices` 均只有 `emulator-5554`，没有可用真机。
- **AI 文字/语音/OCR 未执行**：本机 API 未配置 DeepSeek / 腾讯 ASR / OCR 密钥，且测试账号不在 AI 白名单。
- 未覆盖 JPY 建账与 16 币种切换、按金额/按份数分摊的完整 UI、断网→联网自动同步、成员移除/退群、冲突解决中心、深色模式逐页真机巡检。
- 未做真实生产部署与域名/证书/反向代理联调。

## 判定

核心共享记账、邀请认领、统计、结算、结清、CSV、长图、共享分类与深色主题在模拟器环境通过。  
物理真机与生产环境验收仍需在具备设备、AI 密钥和部署权限后补跑，不能以本记录替代。
