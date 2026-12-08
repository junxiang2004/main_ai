# HOLLYBIZ — Jong

本目录只保留 Jong 的本地预览：Sign in、More、Settings、导航和 AI 空接口。
点击 Sign in 直接进入，不需要账号或 Firebase 配置。
Home 和队友模块入口均为空白，后续接入队友页面即可；没有包含他们的模型或业务实现。

```powershell
flutter pub get
flutter run -d chrome
```

- `lib/main.dart`：入口、主题、路由及共用空白页。
- `lib/pages/account_pages.dart`：SignIn、More、Settings 和导航需要的空白 Home。
- `lib/pages/ai_page.dart`：AI 页面位置。
- `lib/shared/app_store.dart`：本地进入/退出状态。
- `lib/shared/models.dart`：只保留 BusinessProfile、AiResult。
- `lib/shared/common_ui.dart`：只保留导航栏、标题栏、返回和 Home。
- `lib/shared/ai_service.dart`：预留 analyze(eventIds)，不发送请求。
- `lib/shared/main_share.dart`：统一导出共享文件。

检查：`flutter analyze`、`flutter test`。
被移除的文件保存在现有 `original-files-backup.zip` 内。
