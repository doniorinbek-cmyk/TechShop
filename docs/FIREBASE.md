# Следующий этап: Firebase и облачные данные

Главная задача участника №2. Настройка выполняется на компьютере команды с её Firebase-проектом.

1. Создать проект Firebase Console, добавить Android-приложение с applicationId kz.edu.techshop (проверить фактический id в android/app/build.gradle.kts).
2. Добавить зависимости: firebase_core, firebase_auth, cloud_firestore, firebase_messaging; для foreground-уведомлений при необходимости flutter_local_notifications. Использовать совместимые версии через flutter pub add.
3. Установить Firebase CLI и FlutterFire CLI; авторизоваться, выполнить flutterfire configure в сгенерированном Flutter-проекте. Инициализировать Firebase с полученными firebase_options.dart. Не включать приватные серверные ключи в репозиторий.
4. В Firebase Console включить Email/Password Authentication, создать Firestore. Перед публикацией проверить и адаптировать черновик firestore.rules; не использовать режим общего публичного доступа.
5. Схема:
   - users/{uid}: name, email, phone, createdAt, fcmToken (опционально).
   - users/{uid}/favorites/{productId}: title, price, image.
   - users/{uid}/cart/{productId}: title, price, image, quantity.
6. Разработать сервисы авторизации (register, signIn, signOut, authStateChanges), профиля (create, read, update), корзины (create, read, update, delete), избранного.
7. Участник №3: реализовать AuthCubit и маршрутизацию по состоянию сессии; заменить локальную корзину и избранное на репозиторий Firestore, изолировать данные по UID. Обновлять UI только при подтверждённой записи или откатывать оптимистическое изменение при сбое. Язык и тема остаются локальными.
8. FCM: разрешения, токен, обновление, привязка к UID; убрать токен при выходе. Обработать foreground/background и нажатие. Отправку проверить с Firebase Console на реальном устройстве.
9. Проверить критерии ТЗ, в том числе запрет доступа пользователя A к данным B, восстановление сессии, CRUD, обработку ошибок, уведомления в обоих режимах.

Ссылка на документацию: https://firebase.google.com/docs/flutter/setup
# Firebase setup

The source code does not contain credentials or service-account keys. To enable the real backend:

1. Create a Firebase project and register the Android app with the package id from `android/app/build.gradle`.
2. Enable Email/Password in Authentication and create a Cloud Firestore database.
3. Download `google-services.json` into `android/app/` (never commit it if your policy excludes Firebase config).
4. Run `flutterfire configure` or add the generated Firebase options for each platform, then enable the Google Services Gradle plugin.
5. Deploy the included rules with `firebase deploy --only firestore:rules`.
6. For FCM, enable the Android notification permission and configure a notification channel in the Android host app.

The application deliberately catches missing Firebase configuration and starts in local mode, using SharedPreferences for the demo profile, favorites, cart, language and theme. Once Firebase is configured, `FirebaseService` provides Auth, Firestore CRUD and FCM token registration. Passwords are handled only by Firebase Auth and are never stored by the app.
