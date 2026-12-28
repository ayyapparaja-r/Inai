# Traditional Indian Matrimony Platform (Inai Matrimony)

Pan-Indian, multi-religion, 6-language (`en`, `ta`, `te`, `ml`, `kn`, `hi`) matrimony platform with strict dual verification (Mobile + Email), zero-leak server-side contact privacy masking, 10 Poruthams / 36-point Ashtakoota compatibility, real-time STOMP chat, and a separate Web-only RBAC Admin Portal.

## Directory Layout
```text
c:\ai\AlgoTrade\
├── matrimony-secrets\.env        # External secrets OUTSIDE repo
└── Matrimony\
    ├── Backend\                  # Java 21 + Spring Boot 3.3.5 (Gradle)
    ├── Frontend\
    │   ├── user_app\             # Flutter User App (Android, iOS, Responsive Web)
    │   └── admin_web\            # Separate Flutter Web-Only Admin Portal
    ├── docker-compose.yml        # MongoDB 7.x + Mongo Express
    ├── .env.example              # Placeholder template (zero secrets)
    └── e2e_test.py               # Live end-to-end verification suite
```

## Running the Backend

### Mode A: Mock In-Memory Database (Default — Zero MongoDB Setup Required)
```powershell
cd c:\ai\AlgoTrade\Matrimony\Backend
.\gradlew.bat bootRun
```
- Runs on `http://localhost:8090` with `SPRING_PROFILES_ACTIVE=dev,mock` (loaded from `c:\ai\AlgoTrade\matrimony-secrets\.env`).
- Pre-seeded accounts:
  - Super Admin: `admin@inaimatrimony.com` / `Admin@12345`
  - Moderator: `mod@inaimatrimony.com` / `Mod@12345`
  - Support Agent: `support@inaimatrimony.com` / `Support@12345`
  - 8 Verified Sample Alliances (`IM10001`–`IM10008`, password `User@12345`): e.g. `priya.nair@example.com`, `arjun.selvam@example.com`

### Mode B: Switching to MongoDB Later
1. Start MongoDB (`docker compose up -d` or point `MONGODB_URI` to MongoDB Atlas).
2. In `c:\ai\AlgoTrade\matrimony-secrets\.env`, change:
   ```env
   SPRING_PROFILES_ACTIVE=dev,mongo
   ```
3. Restart the backend (`.\gradlew.bat bootRun`). All `@Document` collections, compound indexes, and TTL indexes activate automatically.

## Running the Frontend Apps (Flutter 3.50.1)

### User App (Web / Android / iOS)
```powershell
cd c:\ai\AlgoTrade\Matrimony\Frontend\user_app
& "D:\flutter\bin\flutter.bat" run -d chrome --web-port=8091 --dart-define=API_BASE_URL=http://localhost:8090 --dart-define=WS_BASE_URL=ws://localhost:8090/ws/chat
```

### Admin Portal (Web-Only, Desktop >= 900px)
```powershell
cd c:\ai\AlgoTrade\Matrimony\Frontend\admin_web
& "D:\flutter\bin\flutter.bat" run -d chrome --web-port=8092 --dart-define=API_BASE_URL=http://localhost:8090
```

## Running Tests
```powershell
# 1. Backend unit & SpringBootTest integration tests (including Prod OTP Safety Lock)
cd c:\ai\AlgoTrade\Matrimony\Backend
.\gradlew.bat test

# 2. Live HTTP E2E Test (with Backend running on port 8090)
& "C:\Users\ayyap\AppData\Local\Python\pythoncore-3.12-64\python.exe" c:\ai\AlgoTrade\Matrimony\e2e_test.py

# 3. Frontend static analysis & widget tests
cd c:\ai\AlgoTrade\Matrimony\Frontend\user_app; & "D:\flutter\bin\flutter.bat" analyze; & "D:\flutter\bin\flutter.bat" test
cd c:\ai\AlgoTrade\Matrimony\Frontend\admin_web; & "D:\flutter\bin\flutter.bat" analyze; & "D:\flutter\bin\flutter.bat" test
```
