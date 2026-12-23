# TechShop — версия 0.1

Учебный каталог электроники на Flutter/Dart. Первая сборка исходников по ТЗ; готового APK пока нет.

## Что реализовано в исходном коде
- Четыре вкладки Material 3: каталог, избранное, корзина и локальный профиль.
- Реальный GET /products?limit=0 через Dio и Retrofit (генерация клиента при сборке).
- Выбор категорий электроники из полученных данных, локальный поиск и сортировка.
- Карточка товара, рейтинг, фото из DummyJSON. Цена в USD.
- Корзина: добавление, увеличение/уменьшение количества, удаление и расчёт суммы; избранное.
- Cubit; хранение корзины, избранного, темы, языка, имени и телефона на устройстве через SharedPreferences.
- Интерфейс на русском, казахском и английском; текст и названия из API не переводятся.
- Hero-переход и анимация счётчика корзины.
- Состояния загрузки, пустых результатов, сбоя и повтор запроса.
- Три стартовых автоматизированных теста исходного кода (ещё не выполнены в среде Flutter).

**Важно:** это не финальная экзаменационная версия. Firebase Authentication, Firestore CRUD, FCM, собственная иконка и APK ещё не подключены/не сданы. Профиль локальный, не авторизованный. В приложении нет реальной оплаты. Нет офлайн-каталога: требуется Интернет. Код не компилировался здесь из-за отсутствия SDK.

## Запуск на Windows (VS Code)

1. Установите Flutter SDK и Android Studio (Android SDK и эмулятор). В PowerShell проверьте:
   ```powershell
   flutter doctor
   flutter doctor --android-licenses
   ```
2. Распакуйте архив. Откройте PowerShell в папке `techshop`.
3. Создайте Android-проект из исходников (команда создаёт отдельную папку, существующую не заменяет):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup_android.ps1
   ```
4. Откройте созданную соседнюю папку `techshop_app` в VS Code. Запустите эмулятор или подключите Android-устройство.
   ```powershell
   flutter devices
   flutter run
   ```
5. Для диагностики и тестов: `flutter analyze`, `flutter test`. Для APK после проверки: `flutter build apk --release`.

### Если вы не хотите использовать скрипт
Создайте стандартный проект:
```
flutter create --platforms=android --org kz.edu --project-name techshop techshop_app
```
Замените его pubspec.yaml, lib/ и test/ содержимым архива (удалите стандартный demo widget_test.dart). В AndroidManifest.xml добавьте внутри manifest:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```
Выполните в новом проекте:
```
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter run
```
Файл lib/services/api_service.g.dart создаётся генератором; его намеренно нет в стартовом архиве.

## Распределение работы
| Роль | Папки и следующая задача |
|---|---|
| 1. Дизайн | lib/screens/, lib/widgets/, lib/l10n/ — доработка макетов, адаптивность, собственная иконка, формы входа/регистрации |
| 2. База данных | Firebase, docs/FIREBASE.md, lib/services/ — настройка Auth, CRUD Firestore, FCM; правила доступа |
| 3. Логика | lib/cubit/, lib/models/, lib/repositories/, lib/services/api_service.dart — интеграция Auth/Firestore с Cubit, обработка ошибок и состояния, тесты |

Не хранить пароли в SharedPreferences или Firestore; текущие данные локального профиля предназначены только для прототипа. Не публиковать серверные ключи и приватные ключи.

Документация: https://docs.flutter.dev/ · https://firebase.google.com/docs · https://dummyjson.com/docs/products
