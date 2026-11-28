# AI个人传记 App 前端（Flutter）

对接本仓库 Spring Boot 后端（`/api/v1` 接口，统一响应 `{code,message,data,requestId}`，Bearer Token 认证）。

## 目录结构

```text
app/
├── pubspec.yaml
└── lib/
    ├── main.dart                 # 启动：本地 Token -> 登录页 / 主页
    ├── core/
    │   ├── config.dart           # 后端地址配置
    │   ├── api/                  # ApiClient（统一响应解析/错误码）、PageResult、ApiException
    │   ├── auth/auth_store.dart  # Token 持久化（SharedPreferences）
    │   └── auth/session_guard.dart # 会话失效（10007/10008/401）清 Token 并强制回登录页
    ├── services/                 # 各模块 API：auth/user/home/topic/story/recording/
    │                             # membership/payment/biography/file
    └── ui/
        ├── login_page.dart       # 登录/注册（邮箱+验证码+密码）
        ├── root_page.dart        # 底部导航：首页/故事/传记/我的
        ├── home_page.dart        # GET /api/v1/home 聚合展示
        ├── topic/                # 今日选题（跳过/完成）
        ├── story/                # 故事列表/编辑/AI 润色
        ├── biography/            # 传记列表/章节（生成进度轮询）
        ├── membership/plans_page.dart  # 套餐 + 下单（MOCK 渠道轮询订单状态）
        └── profile/              # 资料/会员/退出/注销
```

## 运行

本目录只包含 Dart 源码（生成环境未安装 Flutter SDK）。安装 Flutter 后执行：

```bash
cd app
flutter create --platforms=android,ios .   # 生成 android/ ios/ 平台工程
flutter pub get
flutter run                                # 默认后端：http://localhost:8080/api/v1
```

后端地址默认取 `http://localhost:8080/api/v1`（见 `lib/core/config.dart`），模拟器/桌面/Web 都能直接访问本机后端：

- Android 模拟器：先执行 `adb reverse tcp:8080 tcp:8080`（模拟器重启后需重新执行），
  把模拟器的 localhost:8080 转发到开发机 8080；多设备时用 `adb -s <serial> reverse ...`；
  若不方便用 adb reverse，可改用 `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1`
- iOS 模拟器 / Windows / macOS / Web：直接用默认的 `http://localhost:8080/api/v1`
- 真机：`flutter run --dart-define=API_BASE_URL=http://<本机局域网IP>:8080/api/v1`
  （需在 Windows 防火墙放行 8080 端口，且手机与开发机同一局域网）
- 明文 HTTP 由 `android/app/src/main/res/xml/network_security_config.xml` 统一放开：
  仅允许 localhost / 127.0.0.1 / 10.0.2.2 / 10.0.3.2 与 127.0.0.0/8、10.0.2.0/24、
  192.168.0.0/16 调试网段，公网地址仍强制 HTTPS（debug/release 行为一致）
- `INTERNET` 权限声明在 `main/AndroidManifest.xml`（Flutter 只会把该权限加到 debug/profile
  清单，release 包若缺少它，所有请求都会变成 `errno = 1` 失败，见下方排查表）

## 网络报错排查

| 报错 | 原因 | 处理 |
| --- | --- | --- |
| `OS Error: Operation not permitted, errno = 1` | 安装包缺少 `android.permission.INTERNET`（Android 直接拒绝创建 socket），常见于 `flutter build apk --release` 的旧包；也可能是系统/ROM 限制了该应用联网 | 权限已声明在 `main/AndroidManifest.xml`，重新构建后**覆盖安装**（权限只在安装时生效）：`flutter build apk --release` → `adb -s <serial> install -r build/app/outputs/flutter-apk/app-release.apk` |
| `Connection refused`（Android `errno = 111`，Windows 桌面运行是 `errno = 1225`） | 模拟器里的 `localhost` 是模拟器自身；或后端未启动 | `adb -s <serial> reverse tcp:8080 tcp:8080`，或改用 `--dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1` |
| `Cleartext HTTP traffic to xxx not permitted` | 目标地址不在 `network_security_config.xml` 放行范围内 | 把该调试地址加入 `domain-config` / `subnet`，或改用 HTTPS |
| `Failed host lookup` | 在设备里写了无法解析的主机名 | 模拟器用 `10.0.2.2`，真机用开发机局域网 IP |
| `Network is unreachable` / 超时 | 设备未联网、跨网段或开发机防火墙拦截 | 确认设备联网、同局域网，防火墙放行 8080 |

> 校验安装包是否带网络权限：`adb -s <serial> shell dumpsys package com.mpx.life_story_app | Select-String INTERNET`

`ApiClient` 已把这些底层异常翻译成上述可操作提示（`ApiException(-1, ...)` 的 message 会附带
排查建议与当前后端地址），无需再猜 `errno`。

## 与后端的对应关系（设计文档 Read.md）

| 页面 | 后端接口 |
| --- | --- |
| 登录/注册 | POST /auth/send-code、/auth/register、/auth/login、/auth/refresh、/auth/logout |
| 首页 | GET /home（§126 聚合） |
| 今日选题 | GET /topics/today、POST /topics/{id}/skip、/complete |
| 故事 | POST/GET/PUT/DELETE /stories、POST /stories/{id}/polish（202 轮询） |
| 传记 | POST /biographies、/generate（202）、GET /progress、/chapters |
| 会员 | GET /memberships/plans、/current |
| 支付 | POST /payment/orders、GET /payment/orders/{orderNo}（MOCK 渠道自动轮询至 PAID） |
