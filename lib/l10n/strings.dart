
const strings = <String, List<String>>{
  // Основные разделы
  'catalog': ['Каталог', 'Каталог', 'Catalog'],
  'favorites': ['Избранное', 'Таңдаулылар', 'Favorites'],
  'cart': ['Корзина', 'Себет', 'Cart'],
  'profile': ['Профиль', 'Профиль', 'Profile'],
  'search': ['Найти электронику', 'Электроника іздеу', 'Search electronics'],
  'all': ['Все', 'Барлығы', 'All'],

  // Категории
  'smartphones': ['Смартфоны', 'Смартфондар', 'Smartphones'],
  'laptops': ['Ноутбуки', 'Ноутбуктер', 'Laptops'],
  'tablets': ['Планшеты', 'Планшеттер', 'Tablets'],
  'mobile-accessories': ['Аксессуары', 'Аксессуарлар', 'Accessories'],

  // Сортировка
  'sort': ['Сортировка', 'Сұрыптау', 'Sort'],
  'default': ['По умолчанию', 'Әдепкі', 'Default'],
  'low': ['Сначала дешевле', 'Арзаны алдымен', 'Price: low first'],
  'high': ['Сначала дороже', 'Қымбаты алдымен', 'Price: high first'],
  'rating': ['По рейтингу', 'Рейтинг бойынша', 'Rating'],

  // Каталог и товары
  'error': [
    'Не удалось загрузить каталог',
    'Каталогты жүктеу мүмкін болмады',
    'Unable to load catalog'
  ],
  'retry': ['Повторить', 'Қайталау', 'Try again'],
  'empty': ['Ничего не найдено', 'Ештеңе табылмады', 'Nothing found'],
  'add': ['В корзину', 'Себетке', 'Add to cart'],
  'added': ['Товар добавлен', 'Тауар қосылды', 'Added to cart'],
  'description': ['Описание', 'Сипаттама', 'Description'],
  'total': ['Итого', 'Барлығы', 'Total'],
  'remove': ['Удалить', 'Жою', 'Remove'],
  'delete': ['Удалить товар', 'Тауарды жою', 'Remove item'],
  'products': ['Товары', 'Тауарлар', 'Products'],
  'more': ['Подробнее', 'Толығырақ', 'Details'],

  // Корзина и избранное
  'emptyCart': [
    'Корзина пока пуста',
    'Себет әзірше бос',
    'Your cart is empty'
  ],
  'emptyFavorites': [
    'Пока нет избранных товаров',
    'Таңдаулы тауарлар жоқ',
    'No favorites yet'
  ],
  'cartNote': [
    'Тестовая корзина',
    'Сынақ себеті',
    'Demo cart'
  ],

  // Профиль и настройки
  'settings': ['Настройки', 'Баптаулар', 'Settings'],
  'language': ['Язык', 'Тіл', 'Language'],
  'theme': ['Тёмная тема', 'Қараңғы тақырып', 'Dark mode'],
  'name': ['Имя', 'Аты', 'Name'],
  'phone': ['Телефон', 'Телефон', 'Phone'],
  'save': ['Сохранить', 'Сақтау', 'Save'],
  'saved': ['Сохранено', 'Сақталды', 'Saved'],
  'demo': [
    'Профиль пользователя',
    'Пайдаланушы профилі',
    'User profile'
  ],
  'guest': ['Гость', 'Қонақ', 'Guest'],
  'logout': [
    'Выйти из аккаунта',
    'Аккаунттан шығу',
    'Log out'
  ],

  // Заказы
  'orders': ['Мои заказы', 'Менің тапсырыстарым', 'My orders'],
  'orderCreated': [
    'Заказ успешно создан',
    'Тапсырыс сәтті жасалды',
    'Order created successfully'
  ],
  'checkout': ['Оформление заказа', 'Тапсырысты рәсімдеу', 'Checkout'],
  'customerName': ['Имя получателя', 'Алушының аты', 'Customer name'],
  'enterName': [
    'Введите имя',
    'Атыңызды енгізіңіз',
    'Enter your name'
  ],
  'enterPhone': [
    'Введите телефон',
    'Телефон нөмірін енгізіңіз',
    'Enter phone number'
  ],
  'address': ['Адрес доставки', 'Жеткізу мекенжайы', 'Delivery address'],
  'enterAddress': [
    'Введите адрес доставки',
    'Жеткізу мекенжайын енгізіңіз',
    'Enter delivery address'
  ],
  'cancel': ['Отмена', 'Бас тарту', 'Cancel'],
  'confirm': ['Подтвердить', 'Растау', 'Confirm'],
  'demoPayment': ['Демо-оплата', 'Демо-төлем', 'Demo payment'],
  'demoPaymentInfo': [
    'Это тестовая оплата. Реальные деньги не списываются.',
    'Бұл сынақ төлемі. Нақты ақша алынбайды.',
    'This is a test payment. No real money will be charged.'
  ],
  'order': ['Заказ', 'Тапсырыс', 'Order'],
  'processing': ['Обработка...', 'Өңделуде...', 'Processing...'],
  'pay': ['Оплатить', 'Төлеу', 'Pay'],

  // Статусы заказов
  'new': ['Новый', 'Жаңа', 'New'],
  'inProgress': ['В обработке', 'Өңделуде', 'In progress'],
  'shipped': ['Отправлен', 'Жіберілді', 'Shipped'],
  'delivered': ['Доставлен', 'Жеткізілді', 'Delivered'],
  'cancelled': ['Отменён', 'Бас тартылды', 'Cancelled'],
  'paid': ['Оплачен', 'Төленді', 'Paid'],
  'notPaid': ['Не оплачен', 'Төленбеген', 'Not paid'],
  'orderStatus': ['Статус заказа', 'Тапсырыс күйі', 'Order status'],

  // Админ-панель
  'accessDenied': [
    'Доступ запрещён',
    'Қол жеткізуге тыйым салынған',
    'Access denied'
  ],
  'loadOrdersError': [
    'Не удалось загрузить заказы',
    'Тапсырыстарды жүктеу мүмкін болмады',
    'Unable to load orders'
  ],
  'manageOrders': [
    'Управление заказами',
    'Тапсырыстарды басқару',
    'Manage orders'
  ],
  'allOrders': ['Все заказы', 'Барлық тапсырыстар', 'All orders'],
  'noOrders': [
    'Заказов пока нет',
    'Әзірше тапсырыстар жоқ',
    'No orders yet'
  ],
  'customer': ['Покупатель', 'Сатып алушы', 'Customer'],
  'email': ['Электронная почта', 'Электрондық пошта', 'Email'],
  'items': ['Товары', 'Тауарлар', 'Items'],
};

String tr(String key, String lang) {
  final index = lang == 'kk' ? 1 : lang == 'en' ? 2 : 0;
  return strings[key]?[index] ?? key;
}
