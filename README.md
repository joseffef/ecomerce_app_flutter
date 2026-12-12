# TechStore Flutter

## Connect to the Laravel API

Start Laravel from its project folder:

```powershell
cd C:\flutterprojects\ecormerce_app_api\ecomerce_app_api
php artisan serve
```

The Flutter app uses `http://10.0.2.2:8000/api/` by default on the Android
emulator and `http://127.0.0.1:8000/api/` on desktop/web.

For a physical phone, connect both devices to the same network, run Laravel with
`php artisan serve --host=0.0.0.0`, then pass the development computer's LAN IP:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/
```

Replace `192.168.1.10` with the computer's actual local IP. Allow port 8000
through the local firewall if needed. Do not expose this development server to
the public internet. Production must use HTTPS and a production API host.

The app gets products, categories, favorites, promotions and order history from
Laravel. The cart stays in the app until checkout; Laravel verifies product
prices and calculates the final order total. An anonymous client UUID is stored
on the device and sent as `X-Client-Id` for favorites and orders.

Product photos can be bundled under `assets/images/` or served by Laravel from
`storage/app/public/images/`. Run `php artisan storage:link` in the API project
to publish backend photos.
