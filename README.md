# Adheris Mobile

## API Configuration (Auto)

The app now auto-selects API base URL:

- Android emulator: `http://10.0.2.2:8000`
- Real device: `http://<localNetworkHost>:8000`
- iOS simulator: `http://127.0.0.1:8000`

To change host for real devices, edit:

- `lib/core/config/app_config.dart` -> `localNetworkHost`

Run backend on LAN:

```bash
cd api
php artisan serve --host=0.0.0.0 --port=8000
```

You can still force a custom URL when needed:

```bash
flutter run --dart-define=API_BASE_URL=http://your-host:8000
```
