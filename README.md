# TechShop

Учебный мобильный каталог электроники на Flutter/Dart.

## Возможности

- каталог DummyJSON через Dio и Retrofit;
- поиск, категории, сортировка и фильтрация;
- избранное и корзина с подсчётом суммы;
- Firebase Authentication, Firestore CRUD и FCM;
- Cubit/BLoC, Material 3, светлая и тёмная темы;
- русский, казахский и английский языки;
- SharedPreferences для локальных настроек;
- Android-платформа и generated Retrofit client.

## Структура

`lib/models` — модели, `lib/screens` — экраны, `lib/widgets` — UI, `lib/cubit` — состояние, `lib/services` — API/Firebase, `lib/repositories` — доступ к данным, `lib/l10n` — локализация.

## Запуск и проверка

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

Настройка Firebase описана в [docs/FIREBASE.md](docs/FIREBASE.md). `google-services.json`, ключи подписи, токены и локальные настройки не должны попадать в Git.

## Ветки

- `main` — стабильная интеграционная ветка;
- `design` — UI, темы, анимации и локализация;
- `database` — Firebase, Firestore и FCM;
- `logic` — Cubit, модели, API и тесты.

## Лицензия

Учебный проект.
