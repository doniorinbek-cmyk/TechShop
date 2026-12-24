# Contributing to TechShop

1. Создавайте ветки от актуальной `main` и делайте небольшие содержательные коммиты.
2. Не добавляйте секреты, `google-services.json`, keystore-файлы, `.dart_tool`, `build` и локальные настройки.
3. Перед pull request запускайте:

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
```

Соблюдайте `flutter_lints`, используйте `dart format` и сохраняйте разделение UI, Cubit, services и repositories. Пароли нельзя хранить в SharedPreferences или Firestore.
