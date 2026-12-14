import 'dart:io';

/// Store-listing variant of the sample ledger, picked with
/// LEDGER_SHOTS_LOCALE (en, fr, de, es, it, ru, ar). Unset keeps the
/// original euro ledger with English sample data.
class ShotLocale {
  const ShotLocale._({
    required this.lang,
    required this.currency,
    required this.travelCurrency,
    required this.travelRate,
    required this.scale,
  });

  final String lang;

  final String currency;

  /// Currency of the fourth wallet, which shows a second currency.
  final String travelCurrency;

  /// Units of [travelCurrency] per unit of [currency].
  final double travelRate;

  /// Multiplier from the euro sample amounts to [currency].
  final double scale;

  bool get isLegacy => lang == 'legacy';

  static const _legacy = ShotLocale._(
    lang: 'legacy',
    currency: 'EUR',
    travelCurrency: 'XAF',
    travelRate: 655.957,
    scale: 1,
  );

  static const _all = {
    'en': ShotLocale._(
        lang: 'en',
        currency: 'USD',
        travelCurrency: 'EUR',
        travelRate: 0.93,
        scale: 1),
    'fr': ShotLocale._(
        lang: 'fr',
        currency: 'EUR',
        travelCurrency: 'USD',
        travelRate: 1.08,
        scale: 1),
    'de': ShotLocale._(
        lang: 'de',
        currency: 'EUR',
        travelCurrency: 'USD',
        travelRate: 1.08,
        scale: 1),
    'es': ShotLocale._(
        lang: 'es',
        currency: 'EUR',
        travelCurrency: 'USD',
        travelRate: 1.08,
        scale: 1),
    'it': ShotLocale._(
        lang: 'it',
        currency: 'EUR',
        travelCurrency: 'USD',
        travelRate: 1.08,
        scale: 1),
    'ru': ShotLocale._(
        lang: 'ru',
        currency: 'RUB',
        travelCurrency: 'USD',
        travelRate: 0.011,
        scale: 90),
    'ar': ShotLocale._(
        lang: 'ar',
        currency: 'SAR',
        travelCurrency: 'USD',
        travelRate: 0.2667,
        scale: 4),
  };

  static final ShotLocale current =
      _all[Platform.environment['LEDGER_SHOTS_LOCALE']] ?? _legacy;

  String get appLang => isLegacy ? 'en' : lang;

  /// Converts a euro sample amount into [currency], rounded the way people
  /// write prices in it.
  double m(num euros) {
    if (scale == 1) return euros.toDouble();
    final v = euros * scale;
    return scale >= 10 ? v.roundToDouble() : (v * 100).roundToDouble() / 100;
  }

  /// Sample-data text (names, merchants, descriptions) in [lang].
  String s(String text) {
    if (isLegacy) return text;
    return _text[text]?[lang] ?? text;
  }

  /// Rewrites a captured API payload: sample text, currencies and amounts.
  dynamic json(dynamic node, [String? key, bool euro = true]) {
    if (isLegacy) return node;
    if (node is Map) {
      final cur = node['currency'];
      final inEuro = cur == null ? euro : cur == 'EUR';
      return node.map((k, v) => MapEntry(k, json(v, k as String, inEuro)));
    }
    if (node is List) return node.map((v) => json(v, key, euro)).toList();
    if (key == 'currency' && node is String) {
      return node == 'EUR' ? currency : travelCurrency;
    }
    if (euro && _moneyKeys.contains(key)) {
      if (node is num) return m(node);
      if (node is String && double.tryParse(node) != null) {
        return m(double.parse(node)).toStringAsFixed(4);
      }
    }
    if (node is String) return s(node);
    return node;
  }

  static const _moneyKeys = {
    'amount',
    'balance',
    'limit',
    'gross_spent',
    'net_spent',
    'remaining',
    'projected_spend',
    'effective_limit',
    'income',
    'expenses',
    'refunds',
    'rollover_in',
  };

  static const Map<String, Map<String, String>> _text = {
    'Rent': {
      'en': 'Rent',
      'fr': 'Loyer',
      'de': 'Miete',
      'es': 'Alquiler',
      'it': 'Affitto',
      'ru': 'Аренда',
      'ar': 'الإيجار',
    },
    'Groceries': {
      'en': 'Groceries',
      'fr': 'Courses',
      'de': 'Lebensmittel',
      'es': 'Supermercado',
      'it': 'Spesa',
      'ru': 'Продукты',
      'ar': 'البقالة',
    },
    'Eating out': {
      'en': 'Eating out',
      'fr': 'Restaurants',
      'de': 'Auswärts essen',
      'es': 'Comer fuera',
      'it': 'Ristoranti',
      'ru': 'Кафе и рестораны',
      'ar': 'المطاعم',
    },
    'Transport': {
      'en': 'Transport',
      'fr': 'Transports',
      'de': 'Mobilität',
      'es': 'Transporte',
      'it': 'Trasporti',
      'ru': 'Транспорт',
      'ar': 'المواصلات',
    },
    'Subscriptions': {
      'en': 'Subscriptions',
      'fr': 'Abonnements',
      'de': 'Abos',
      'es': 'Suscripciones',
      'it': 'Abbonamenti',
      'ru': 'Подписки',
      'ar': 'الاشتراكات',
    },
    'Shopping': {
      'en': 'Shopping',
      'fr': 'Shopping',
      'de': 'Einkäufe',
      'es': 'Compras',
      'it': 'Shopping',
      'ru': 'Покупки',
      'ar': 'التسوق',
    },
    'Utilities': {
      'en': 'Utilities',
      'fr': 'Factures',
      'de': 'Nebenkosten',
      'es': 'Suministros',
      'it': 'Bollette',
      'ru': 'Коммунальные',
      'ar': 'الفواتير',
    },
    'Salary': {
      'en': 'Salary',
      'fr': 'Salaire',
      'de': 'Gehalt',
      'es': 'Nómina',
      'it': 'Stipendio',
      'ru': 'Зарплата',
      'ar': 'الراتب',
    },
    'Freelance': {
      'en': 'Freelance',
      'fr': 'Freelance',
      'de': 'Freelance',
      'es': 'Freelance',
      'it': 'Freelance',
      'ru': 'Фриланс',
      'ar': 'عمل حر',
    },
    'Refunds': {
      'en': 'Refunds',
      'fr': 'Remboursements',
      'de': 'Erstattungen',
      'es': 'Reembolsos',
      'it': 'Rimborsi',
      'ru': 'Возвраты',
      'ar': 'المستردات',
    },
    'Home': {
      'en': 'Home',
      'fr': 'Maison',
      'de': 'Zuhause',
      'es': 'Hogar',
      'it': 'Casa',
      'ru': 'Дом',
      'ar': 'المنزل',
    },
    'Transfer to Cash': {
      'en': 'Transfer to Cash',
      'fr': 'Virement vers Espèces',
      'de': 'Umbuchung auf Bargeld',
      'es': 'Traspaso a Efectivo',
      'it': 'Trasferimento a Contanti',
      'ru': 'Перевод в Наличные',
      'ar': 'تحويل إلى النقد',
    },
    'Main account': {
      'en': 'Checking',
      'fr': 'Compte courant',
      'de': 'Girokonto',
      'es': 'Cuenta corriente',
      'it': 'Conto corrente',
      'ru': 'Основной счёт',
      'ar': 'الحساب الجاري',
    },
    'Savings': {
      'en': 'Savings',
      'fr': 'Épargne',
      'de': 'Sparkonto',
      'es': 'Ahorros',
      'it': 'Risparmi',
      'ru': 'Накопления',
      'ar': 'المدخرات',
    },
    'Cash': {
      'en': 'Cash',
      'fr': 'Espèces',
      'de': 'Bargeld',
      'es': 'Efectivo',
      'it': 'Contanti',
      'ru': 'Наличные',
      'ar': 'النقد',
    },
    'MTN MoMo': {
      'en': 'Travel card',
      'fr': 'Carte voyage',
      'de': 'Reisekarte',
      'es': 'Tarjeta de viaje',
      'it': 'Carta viaggio',
      'ru': 'Карта для поездок',
      'ar': 'بطاقة السفر',
    },
    'MTN airtime': {
      'en': 'Hotel in Lisbon',
      'fr': 'Hôtel à New York',
      'de': 'Hotel in New York',
      'es': 'Hotel en Nueva York',
      'it': 'Hotel a New York',
      'ru': 'Отель в Дубае',
      'ar': 'فندق في لندن',
    },
    'Household': {
      'en': 'Household',
      'fr': 'Foyer',
      'de': 'Haushalt',
      'es': 'Hogar',
      'it': 'Famiglia',
      'ru': 'Семья',
      'ar': 'الأسرة',
    },
    'Achu family': {
      'en': 'Achu family',
      'fr': 'Famille Achu',
      'de': 'Familie Achu',
      'es': 'Familia Achu',
      'it': 'Famiglia Achu',
      'ru': 'Семья Ачу',
      'ar': 'عائلة أتشو',
    },
    'Home and groceries': {
      'en': 'Home and groceries',
      'fr': 'Maison et courses',
      'de': 'Haushalt und Einkauf',
      'es': 'Casa y compras',
      'it': 'Casa e spesa',
      'ru': 'Дом и продукты',
      'ar': 'المنزل والبقالة',
    },
    'Tomás Reyes': {
      'en': 'Tom Reyes',
      'fr': 'Thomas Rey',
      'de': 'Tobias Reiter',
      'es': 'Tomás Reyes',
      'it': 'Tommaso Re',
      'ru': 'Тимур Рахимов',
      'ar': 'طارق الرشيد',
    },
    'Lucas Martin': {
      'en': 'Luke Martin',
      'fr': 'Lucas Martin',
      'de': 'Lukas Martens',
      'es': 'Lucas Martín',
      'it': 'Luca Martini',
      'ru': 'Лука Мартынов',
      'ar': 'لؤي منصور',
    },
    'Chez Lou': {
      'en': "Lou's Diner",
      'fr': 'Chez Lou',
      'de': 'Bistro Lou',
      'es': 'Casa Lucía',
      'it': 'Trattoria da Lou',
      'ru': 'Кафе «Лу»',
      'ar': 'مطعم الريم',
    },
    'Studio Nka': {
      'en': 'Studio Nka',
      'fr': 'Studio Nka',
      'de': 'Studio Nka',
      'es': 'Estudio Nka',
      'it': 'Studio Nka',
      'ru': 'Студия Nka',
      'ar': 'استوديو نكا',
    },
    'Lunch at Chez Lou': {
      'en': "Lunch at Lou's Diner",
      'fr': 'Déjeuner chez Lou',
      'de': 'Mittagessen im Bistro Lou',
      'es': 'Comida en Casa Lucía',
      'it': 'Pranzo alla Trattoria da Lou',
      'ru': 'Обед в кафе «Лу»',
      'ar': 'غداء في مطعم الريم',
    },
    'Bolt ride home': {
      'en': 'Lyft ride home',
      'fr': 'Trajet Bolt',
      'de': 'Taxi nach Hause',
      'es': 'Cabify a casa',
      'it': 'Taxi verso casa',
      'ru': 'Такси домой',
      'ar': 'مشوار أوبر',
    },
    'Carrefour Market': {
      'en': "Trader Joe's",
      'fr': 'Carrefour Market',
      'de': 'REWE',
      'es': 'Mercadona',
      'it': 'Esselunga',
      'ru': 'Пятёрочка',
      'ar': 'كارفور',
    },
    'Netflix': {
      'en': 'Netflix',
      'fr': 'Netflix',
      'de': 'Netflix',
      'es': 'Netflix',
      'it': 'Netflix',
      'ru': 'Кинопоиск',
      'ar': 'نتفليكس',
    },
    'Spotify': {
      'en': 'Spotify',
      'fr': 'Spotify',
      'de': 'Spotify',
      'es': 'Spotify',
      'it': 'Spotify',
      'ru': 'Яндекс Музыка',
      'ar': 'سبوتيفاي',
    },
    'Logo for Studio Nka': {
      'en': 'Logo for Studio Nka',
      'fr': 'Logo pour Studio Nka',
      'de': 'Logo für Studio Nka',
      'es': 'Logo para Estudio Nka',
      'it': 'Logo per Studio Nka',
      'ru': 'Логотип для студии Nka',
      'ar': 'شعار لاستوديو نكا',
    },
    'Pharmacie du Centre': {
      'en': 'CVS Pharmacy',
      'fr': 'Pharmacie du Centre',
      'de': 'Apotheke am Markt',
      'es': 'Farmacia Central',
      'it': 'Farmacia Centrale',
      'ru': 'Аптека у дома',
      'ar': 'صيدلية المدينة',
    },
    'Tomás paid back': {
      'en': 'Tom paid back',
      'fr': 'Thomas a remboursé',
      'de': 'Tobias hat zurückgezahlt',
      'es': 'Tomás me devolvió',
      'it': 'Tommaso ha restituito',
      'ru': 'Тимур вернул долг',
      'ar': 'طارق سدد الدين',
    },
    'Lent to Tomás': {
      'en': 'Lent to Tom',
      'fr': 'Prêté à Thomas',
      'de': 'An Tobias verliehen',
      'es': 'Prestado a Tomás',
      'it': 'Prestito a Tommaso',
      'ru': 'Одолжил Тимуру',
      'ar': 'سلفة لطارق',
    },
    'Zara': {
      'en': 'Zara',
      'fr': 'Zara',
      'de': 'Zara',
      'es': 'Zara',
      'it': 'Zara',
      'ru': 'Ozon',
      'ar': 'زارا',
    },
    'Zara return': {
      'en': 'Zara return',
      'fr': 'Retour Zara',
      'de': 'Zara Rückerstattung',
      'es': 'Devolución Zara',
      'it': 'Reso Zara',
      'ru': 'Возврат Ozon',
      'ar': 'استرجاع زارا',
    },
    'Café Nuit': {
      'en': 'Blue Bottle Coffee',
      'fr': 'Café Nuit',
      'de': 'Café Nuit',
      'es': 'Café Nuit',
      'it': 'Bar Centrale',
      'ru': 'Кофейня «Ночь»',
      'ar': 'مقهى الليل',
    },
    'Uber Eats': {
      'en': 'DoorDash',
      'fr': 'Uber Eats',
      'de': 'Lieferando',
      'es': 'Glovo',
      'it': 'Deliveroo',
      'ru': 'Яндекс Еда',
      'ar': 'هنقرستيشن',
    },
    'EDF electricity': {
      'en': 'Con Edison bill',
      'fr': 'Électricité EDF',
      'de': 'Stadtwerke Strom',
      'es': 'Luz Iberdrola',
      'it': 'Bolletta Enel',
      'ru': 'Электричество',
      'ar': 'فاتورة الكهرباء',
    },
    'Navigo monthly pass': {
      'en': 'Monthly MetroCard',
      'fr': 'Pass Navigo mensuel',
      'de': 'BVG Monatskarte',
      'es': 'Abono transporte',
      'it': 'Abbonamento ATM',
      'ru': 'Проездной «Тройка»',
      'ar': 'اشتراك المترو الشهري',
    },
    'Salary, Atelier Vert': {
      'en': 'Salary, Greenleaf Studio',
      'fr': 'Salaire, Atelier Vert',
      'de': 'Gehalt, Atelier Grün',
      'es': 'Nómina, Estudio Verde',
      'it': 'Stipendio, Atelier Verde',
      'ru': 'Зарплата, «Зелёное ателье»',
      'ar': 'الراتب، مرسم الأخضر',
    },
    'Monthly rent': {
      'en': 'Monthly rent',
      'fr': 'Loyer mensuel',
      'de': 'Monatsmiete',
      'es': 'Alquiler mensual',
      'it': 'Affitto mensile',
      'ru': 'Аренда за месяц',
      'ar': 'الإيجار الشهري',
    },
    'Marche Saint-Quentin': {
      'en': 'Farmers market',
      'fr': 'Marché Saint-Quentin',
      'de': 'Wochenmarkt',
      'es': 'Mercado de San Miguel',
      'it': 'Mercato rionale',
      'ru': 'Рынок',
      'ar': 'سوق الخضار',
    },
    'Maya': {
      'en': 'Maya',
      'fr': 'Maya',
      'de': 'Maya',
      'es': 'Maya',
      'it': 'Maya',
      'ru': 'Майя',
      'ar': 'مايا',
    },
    'Achu': {
      'en': 'Achu',
      'fr': 'Achu',
      'de': 'Achu',
      'es': 'Achu',
      'it': 'Achu',
      'ru': 'Ачу',
      'ar': 'أتشو',
    },
    'Bank statement, October.pdf': {
      'en': 'Bank statement, October.pdf',
      'fr': 'Relevé bancaire, octobre.pdf',
      'de': 'Kontoauszug Oktober.pdf',
      'es': 'Extracto bancario, octubre.pdf',
      'it': 'Estratto conto, ottobre.pdf',
      'ru': 'Выписка, октябрь.pdf',
      'ar': 'كشف الحساب، أكتوبر.pdf',
    },
    'CB UBER EATS PARIS': {
      'en': 'DOORDASH*ORDER NEW YORK',
      'fr': 'CB UBER EATS PARIS',
      'de': 'KARTENZAHLUNG LIEFERANDO BERLIN',
      'es': 'COMPRA TARJ. GLOVO MADRID',
      'it': 'PAGAMENTO POS DELIVEROO MILANO',
      'ru': 'ОПЛАТА ЯНДЕКС ЕДА МОСКВА',
      'ar': 'شراء هنقرستيشن الرياض',
    },
    'CB PAYPAL *ABCSTORE': {
      'en': 'PAYPAL *ABCSTORE',
      'fr': 'CB PAYPAL *ABCSTORE',
      'de': 'PAYPAL *ABCSTORE',
      'es': 'COMPRA PAYPAL *ABCSTORE',
      'it': 'PAYPAL *ABCSTORE',
      'ru': 'ОПЛАТА OZON.RU',
      'ar': 'شراء أمازون',
    },
    'RETRAIT DAB 25/10': {
      'en': 'ATM WITHDRAWAL 10/25',
      'fr': 'RETRAIT DAB 25/10',
      'de': 'BARGELDAUSZAHLUNG 25.10',
      'es': 'REINTEGRO CAJERO 25/10',
      'it': 'PRELIEVO BANCOMAT 25/10',
      'ru': 'СНЯТИЕ НАЛИЧНЫХ 25.10',
      'ar': 'سحب نقدي 25/10',
    },
    'CB SPOTIFY': {
      'en': 'SPOTIFY USA',
      'fr': 'CB SPOTIFY',
      'de': 'SPOTIFY AB',
      'es': 'COMPRA SPOTIFY',
      'it': 'SPOTIFY AB',
      'ru': 'ЯНДЕКС МУЗЫКА',
      'ar': 'سبوتيفاي',
    },
    'Log 12.50 lunch at Chez Lou, cash. Am I over on eating out?': {
      'en': "Log 12.50 lunch at Lou's Diner, cash. Am I over on eating out?",
      'fr': 'Ajoute 12,50 déjeuner chez Lou, espèces. Je dépasse mon budget '
          'restaurants ?',
      'de': '12,50 Mittagessen im Bistro Lou, bar. Bin ich beim Auswärtsessen '
          'drüber?',
      'es': 'Apunta 12,50 de comida en Casa Lucía, efectivo. ¿Me paso en comer '
          'fuera?',
      'it': 'Registra 12,50 pranzo alla Trattoria da Lou, contanti. Sono oltre '
          'il budget ristoranti?',
      'ru': 'Запиши 1125 за обед в кафе «Лу», наличными. Я превысил бюджет на '
          'кафе?',
      'ar': 'سجّل 50 غداء في مطعم الريم نقدًا. هل تجاوزت ميزانية المطاعم؟',
    },
    'Record expense of 12.5 at Chez Lou': {
      'en': "Record expense of 12.5 at Lou's Diner",
      'fr': 'Enregistrer une dépense de 12,5 chez Lou',
      'de': 'Ausgabe von 12,5 im Bistro Lou erfassen',
      'es': 'Registrar gasto de 12,5 en Casa Lucía',
      'it': 'Registra spesa di 12,5 alla Trattoria da Lou',
      'ru': 'Записать расход 1125 в кафе «Лу»',
      'ar': 'تسجيل مصروف 50 في مطعم الريم',
    },
    'Expense': {
      'en': 'Expense',
      'fr': 'Dépense',
      'de': 'Ausgabe',
      'es': 'Gasto',
      'it': 'Spesa',
      'ru': 'Расход',
      'ar': 'مصروف',
    },
  };

  /// The assistant's reply in the chat shot; [over] and [limit] are already
  /// formatted money strings.
  String chatReply(String over, String limit) {
    switch (lang) {
      case 'fr':
        return "Oui, **$over de plus** que le budget de $limit. Voici le "
            'déjeuner :';
      case 'de':
        return 'Ja, **$over über** dem Budget von $limit. Hier das '
            'Mittagessen:';
      case 'es':
        return 'Sí, **$over por encima** del presupuesto de $limit. Aquí '
            'tienes la comida:';
      case 'it':
        return 'Sì, **$over oltre** il budget di $limit. Ecco il pranzo:';
      case 'ru':
        return 'Да, **на $over больше** бюджета в $limit. Вот обед:';
      case 'ar':
        return 'نعم، **تجاوزت بمقدار $over** ميزانية $limit. هذا هو الغداء:';
      default:
        return "Yes, **$over over** the $limit budget. Here's the lunch:";
    }
  }
}
