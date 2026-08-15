import Foundation

// MARK: - Language selection
// Widgets support: English, 简体中文, Русский, Українська.
// If the system language is anything else — English is used.

enum Lang: String, CaseIterable {
    case en, ru, uk, zh

    var locale: Locale {
        switch self {
        case .en: return Locale(identifier: "en_US")
        case .ru: return Locale(identifier: "ru_RU")
        case .uk: return Locale(identifier: "uk_UA")
        case .zh: return Locale(identifier: "zh_CN")
        }
    }

    var decimalSeparator: String {
        switch self {
        case .ru, .uk: return ","
        default: return "."
        }
    }
}

enum L10n {
    /// Set from the shared state file inside the widget extension,
    /// where reading the system locale (cfprefsd) is unsafe.
    static var forcedLang: Lang?

    static var current: Lang {
        if let f = forcedLang { return f }
        for pref in Locale.preferredLanguages {
            let p = pref.lowercased()
            if p.hasPrefix("ru") { return .ru }
            if p.hasPrefix("uk") { return .uk }
            if p.hasPrefix("zh") { return .zh }
            if p.hasPrefix("en") { return .en }
        }
        return .en
    }

    static func t(_ key: Key) -> String {
        guard let table = strings[key] else { return key.rawValue }
        return table[current] ?? table[.en] ?? key.rawValue
    }

    static func tf(_ key: Key, _ args: CVarArg...) -> String {
        String(format: t(key), arguments: args)
    }

    enum Key: String, CaseIterable {
        // General
        case appName, updated, justNow, configure, noData
        // Widget titles
        case wBalance, wToday, wWeek, wLeader, wCost, wTodayModels, wWeekDays,
             wBalanceToday, wWeekCost, wWeekDetail, wMonth30, wOverview, wDashboard
        // Widget descriptions
        case wBalanceDesc, wTodayDesc, wWeekDesc, wLeaderDesc, wCostDesc,
             wTodayModelsDesc, wWeekDaysDesc, wBalanceTodayDesc, wWeekCostDesc,
             wWeekDetailDesc, wMonth30Desc, wOverviewDesc, wDashboardDesc
        // Widget content
        case balance, bonus, today, week, month, spending, yesterday,
             vsYesterday, vsPrevWeek, perDay, max, topModel, total, models,
             cost, tokens, leaderToday, last7, last30, weekByModels,
             todayByModels, weekDaysTitle, weekCostTitle, amongModels
        // Settings
        case settings, sectionAccess, sectionRefresh, sectionWidgets,
             sectionGallery, tokenField, tokenHelp, howToGetToken, apiKeyField,
             apiKeyHelp, save, saved, test, statusOk, statusNoAuth, statusAuthFail,
             statusNetworkFail, refreshNow, interval, lastFetch,
             widgetsHelp, gallery, openUsage, quit, updatedAt
        // Labels
        case dsBalance, dsBalanceShort, todayCost
    }

    static let strings: [Key: [Lang: String]] = [
        // ── General ──────────────────────────────────────────────
        .appName: [
            .en: "DeepSeek Stats", .ru: "DeepSeek Stats",
            .uk: "DeepSeek Stats", .zh: "DeepSeek Stats"
        ],
        .updated: [
            .en: "Updated", .ru: "Обновлено", .uk: "Оновлено", .zh: "更新于"
        ],
        .justNow: [
            .en: "just now", .ru: "только что", .uk: "щойно", .zh: "刚刚"
        ],
        .configure: [
            .en: "No data yet.\nOpen the app to set up",
            .ru: "Данных пока нет.\nОткройте приложение, чтобы настроить",
            .uk: "Даних поки немає.\nВідкрийте застосунок, щоб налаштувати",
            .zh: "暂无数据。\n打开应用进行设置"
        ],
        .noData: [
            .en: "No data", .ru: "Нет данных", .uk: "Немає даних", .zh: "暂无数据"
        ],

        // ── Widget titles ────────────────────────────────────────
        .wBalance: [
            .en: "Balance", .ru: "Баланс", .uk: "Баланс", .zh: "余额"
        ],
        .wToday: [
            .en: "Today", .ru: "Сегодня", .uk: "Сьогодні", .zh: "今日"
        ],
        .wWeek: [
            .en: "Week", .ru: "Неделя", .uk: "Тиждень", .zh: "本周"
        ],
        .wLeader: [
            .en: "Model Leader", .ru: "Лидер моделей", .uk: "Лідер моделей",
            .zh: "模型领先"
        ],
        .wCost: [
            .en: "Spending", .ru: "Расходы", .uk: "Витрати", .zh: "费用"
        ],
        .wTodayModels: [
            .en: "Today by Model", .ru: "Сегодня по моделям",
            .uk: "Сьогодні за моделями", .zh: "今日按模型"
        ],
        .wWeekDays: [
            .en: "Week · Days", .ru: "Неделя · Дни", .uk: "Тиждень · Дні",
            .zh: "本周 · 每日"
        ],
        .wBalanceToday: [
            .en: "Balance + Today", .ru: "Баланс и сегодня",
            .uk: "Баланс і сьогодні", .zh: "余额与今日"
        ],
        .wWeekCost: [
            .en: "Week · Cost", .ru: "Неделя · Стоимость",
            .uk: "Тиждень · Вартість", .zh: "本周 · 费用"
        ],
        .wWeekDetail: [
            .en: "Week by Model", .ru: "Неделя по моделям",
            .uk: "Тиждень за моделями", .zh: "本周按模型"
        ],
        .wMonth30: [
            .en: "Last 30 Days", .ru: "Последние 30 дней",
            .uk: "Останні 30 днів", .zh: "最近30天"
        ],
        .wOverview: [
            .en: "Overview", .ru: "Обзор", .uk: "Огляд", .zh: "总览"
        ],
        .wDashboard: [
            .en: "Dashboard", .ru: "Дашборд", .uk: "Панель", .zh: "仪表盘"
        ],

        // ── Widget descriptions ──────────────────────────────────
        .wBalanceDesc: [
            .en: "Your DeepSeek account balance",
            .ru: "Баланс вашего аккаунта DeepSeek",
            .uk: "Баланс вашого акаунта DeepSeek",
            .zh: "你的 DeepSeek 账户余额"
        ],
        .wTodayDesc: [
            .en: "Tokens spent today and the top model",
            .ru: "Токены за сегодня и топ-модель",
            .uk: "Токени за сьогодні та топ-модель",
            .zh: "今日消耗的 Token 与主要模型"
        ],
        .wWeekDesc: [
            .en: "Token totals for the last 7 days",
            .ru: "Токены за последние 7 дней",
            .uk: "Токени за останні 7 днів",
            .zh: "最近7天 Token 总量"
        ],
        .wLeaderDesc: [
            .en: "Today's most-used model",
            .ru: "Самая используемая модель за сегодня",
            .uk: "Найбільш використовувана модель сьогодні",
            .zh: "今日使用最多的模型"
        ],
        .wCostDesc: [
            .en: "Spending today and this week",
            .ru: "Расходы за сегодня и неделю",
            .uk: "Витрати за сьогодні та тиждень",
            .zh: "今日与本周费用"
        ],
        .wTodayModelsDesc: [
            .en: "Tokens per model for today",
            .ru: "Токены по моделям за сегодня",
            .uk: "Токени за моделями сьогодні",
            .zh: "今日各模型 Token"
        ],
        .wWeekDaysDesc: [
            .en: "Tokens per day for the last 7 days",
            .ru: "Токены по дням за неделю",
            .uk: "Токени по днях за тиждень",
            .zh: "最近7天每日 Token"
        ],
        .wBalanceTodayDesc: [
            .en: "Balance and today's usage side by side",
            .ru: "Баланс и использование за сегодня",
            .uk: "Баланс і використання за сьогодні",
            .zh: "余额与今日用量"
        ],
        .wWeekCostDesc: [
            .en: "Daily cost for the last 7 days",
            .ru: "Ежедневные расходы за неделю",
            .uk: "Щоденні витрати за тиждень",
            .zh: "最近7天每日费用"
        ],
        .wWeekDetailDesc: [
            .en: "Full week breakdown per model",
            .ru: "Полная разбивка недели по моделям",
            .uk: "Повна розбивка тижня за моделями",
            .zh: "本周各模型完整明细"
        ],
        .wMonth30Desc: [
            .en: "Tokens and cost for the last 30 days",
            .ru: "Токены и расходы за 30 дней",
            .uk: "Токени та витрати за 30 днів",
            .zh: "近30天 Token 与费用"
        ],
        .wOverviewDesc: [
            .en: "Balance, week chart and top models",
            .ru: "Баланс, график недели и топ-модели",
            .uk: "Баланс, графік тижня та топ-моделі",
            .zh: "余额、本周图表与主要模型"
        ],
        .wDashboardDesc: [
            .en: "Everything on one screen",
            .ru: "Всё на одном экране",
            .uk: "Все на одному екрані",
            .zh: "一屏总览"
        ],

        // ── Widget content ───────────────────────────────────────
        .balance: [
            .en: "Balance", .ru: "Баланс", .uk: "Баланс", .zh: "余额"
        ],
        .bonus: [
            .en: "granted", .ru: "подарено", .uk: "подаровано", .zh: "赠送"
        ],
        .today: [
            .en: "Today", .ru: "Сегодня", .uk: "Сьогодні", .zh: "今日"
        ],
        .week: [
            .en: "Week", .ru: "Неделя", .uk: "Тиждень", .zh: "本周"
        ],
        .month: [
            .en: "Month", .ru: "Месяц", .uk: "Місяць", .zh: "本月"
        ],
        .spending: [
            .en: "Spending", .ru: "Расходы", .uk: "Витрати", .zh: "费用"
        ],
        .yesterday: [
            .en: "Yesterday", .ru: "Вчера", .uk: "Вчора", .zh: "昨日"
        ],
        .vsYesterday: [
            .en: "vs yesterday", .ru: "к вчера", .uk: "до вчора", .zh: "较昨日"
        ],
        .vsPrevWeek: [
            .en: "vs last week", .ru: "к прошлой неделе",
            .uk: "до минулого тижня", .zh: "较上周"
        ],
        .perDay: [
            .en: "per day", .ru: "в день", .uk: "на день", .zh: "日均"
        ],
        .max: [
            .en: "max", .ru: "макс", .uk: "макс", .zh: "峰值"
        ],
        .topModel: [
            .en: "top model", .ru: "топ-модель", .uk: "топ-модель",
            .zh: "主要模型"
        ],
        .total: [
            .en: "Total", .ru: "Итого", .uk: "Разом", .zh: "总计"
        ],
        .models: [
            .en: "Models", .ru: "Модели", .uk: "Моделі", .zh: "模型"
        ],
        .cost: [
            .en: "Cost", .ru: "Стоимость", .uk: "Вартість", .zh: "费用"
        ],
        .tokens: [
            .en: "tokens", .ru: "токенов", .uk: "токенів", .zh: "Token"
        ],
        .leaderToday: [
            .en: "Today's leader", .ru: "Лидер дня", .uk: "Лідер дня",
            .zh: "今日领先"
        ],
        .last7: [
            .en: "7 days", .ru: "7 дней", .uk: "7 днів", .zh: "近7天"
        ],
        .last30: [
            .en: "30 days", .ru: "30 дней", .uk: "30 днів", .zh: "近30天"
        ],
        .weekByModels: [
            .en: "Week by model", .ru: "Неделя по моделям",
            .uk: "Тиждень за моделями", .zh: "本周按模型"
        ],
        .todayByModels: [
            .en: "Today by model", .ru: "Сегодня по моделям",
            .uk: "Сьогодні за моделями", .zh: "今日按模型"
        ],
        .weekDaysTitle: [
            .en: "Week · days", .ru: "Неделя · дни", .uk: "Тиждень · дні",
            .zh: "本周 · 每日"
        ],
        .weekCostTitle: [
            .en: "Week · cost", .ru: "Неделя · стоимость",
            .uk: "Тиждень · вартість", .zh: "本周 · 费用"
        ],
        .amongModels: [
            .en: "among %d models", .ru: "среди %d моделей",
            .uk: "серед %d моделей", .zh: "共 %d 个模型"
        ],

        // ── Settings ─────────────────────────────────────────────
        .settings: [
            .en: "Settings", .ru: "Настройки", .uk: "Налаштування", .zh: "设置"
        ],
        .sectionAccess: [
            .en: "Access", .ru: "Доступ", .uk: "Доступ", .zh: "访问权限"
        ],
        .sectionRefresh: [
            .en: "Refresh", .ru: "Обновление", .uk: "Оновлення", .zh: "刷新"
        ],
        .sectionWidgets: [
            .en: "Widgets", .ru: "Виджеты", .uk: "Віджети", .zh: "小组件"
        ],
        .sectionGallery: [
            .en: "Widget gallery", .ru: "Превью виджетов",
            .uk: "Прев'ю віджетів", .zh: "小组件预览"
        ],
        .tokenField: [
            .en: "Platform token (userToken)",
            .ru: "Токен платформы (userToken)",
            .uk: "Токен платформи (userToken)",
            .zh: "平台令牌 (userToken)"
        ],
        .tokenHelp: [
            .en: "How to get the token", .ru: "Как получить токен",
            .uk: "Як отримати токен", .zh: "如何获取令牌"
        ],
        .howToGetToken: [
            .en: """
            1. Open platform.deepseek.com and sign in
            2. Press ⌥⌘I to open Developer Tools
            3. Go to Application → Local Storage → https://platform.deepseek.com
            4. Find the userToken key and copy the value field of its JSON
            5. Paste it into the field below
            """,
            .ru: """
            1. Откройте platform.deepseek.com и войдите
            2. Нажмите ⌥⌘I, чтобы открыть инструменты разработчика
            3. Вкладка «Приложение» → Local Storage → https://platform.deepseek.com
            4. Найдите ключ userToken и скопируйте поле value его JSON
            5. Вставьте токен в поле ниже
            """,
            .uk: """
            1. Відкрийте platform.deepseek.com та увійдіть
            2. Натисніть ⌥⌘I, щоб відкрити інструменти розробника
            3. Вкладка «Додаток» → Local Storage → https://platform.deepseek.com
            4. Знайдіть ключ userToken і скопіюйте поле value його JSON
            5. Вставте токен у поле нижче
            """,
            .zh: """
            1. 打开 platform.deepseek.com 并登录
            2. 按 ⌥⌘I 打开开发者工具
            3. 应用 → Local Storage → https://platform.deepseek.com
            4. 找到 userToken 键，复制其 JSON 的 value 字段
            5. 将令牌粘贴到下方输入框
            """
        ],
        .apiKeyField: [
            .en: "API key (optional)", .ru: "API-ключ (необязательно)",
            .uk: "API-ключ (необов'язково)", .zh: "API 密钥（可选）"
        ],
        .apiKeyHelp: [
            .en: "Optional. Used only for the balance via the official API.",
            .ru: "Необязательно. Используется только для баланса через официальный API.",
            .uk: "Необов'язково. Використовується лише для балансу через офіційний API.",
            .zh: "可选。仅通过官方 API 获取余额。"
        ],
        .save: [
            .en: "Save", .ru: "Сохранить", .uk: "Зберегти", .zh: "保存"
        ],
        .saved: [
            .en: "Saved", .ru: "Сохранено", .uk: "Збережено", .zh: "已保存"
        ],
        .test: [
            .en: "Test", .ru: "Проверить", .uk: "Перевірити", .zh: "测试"
        ],
        .statusOk: [
            .en: "Connected", .ru: "Подключено", .uk: "Підключено", .zh: "已连接"
        ],
        .statusNoAuth: [
            .en: "Token not set", .ru: "Токен не задан", .uk: "Токен не задано",
            .zh: "未设置令牌"
        ],
        .statusAuthFail: [
            .en: "Token is invalid or expired",
            .ru: "Токен недействителен или истёк",
            .uk: "Токен недійсний або застарів",
            .zh: "令牌无效或已过期"
        ],
        .statusNetworkFail: [
            .en: "Network error", .ru: "Ошибка сети", .uk: "Помилка мережі",
            .zh: "网络错误"
        ],
        .refreshNow: [
            .en: "Refresh now", .ru: "Обновить сейчас",
            .uk: "Оновити зараз", .zh: "立即刷新"
        ],
        .interval: [
            .en: "Refresh interval (min)", .ru: "Интервал обновления (мин)",
            .uk: "Інтервал оновлення (хв)", .zh: "刷新间隔（分钟）"
        ],
        .lastFetch: [
            .en: "Last refresh", .ru: "Последнее обновление",
            .uk: "Останнє оновлення", .zh: "上次刷新"
        ],
        .dsBalance: [
            .en: "DeepSeek API Balance", .ru: "Баланс DeepSeek API",
            .uk: "Баланс DeepSeek API", .zh: "DeepSeek API 余额"
        ],
        .dsBalanceShort: [
            .en: "DeepSeek Balance", .ru: "Баланс DeepSeek",
            .uk: "Баланс DeepSeek", .zh: "DeepSeek 余额"
        ],
        .todayCost: [
            .en: "Today's cost", .ru: "Расходы за сегодня",
            .uk: "Витрати за сьогодні", .zh: "今日费用"
        ],
        .widgetsHelp: [
            .en: """
            Right-click the desktop → Edit Widgets (macOS 26), or open \
            Notification Center → search for DeepSeek Stats.
            """,
            .ru: """
            Кликните правой кнопкой по рабочему столу → «Настроить виджеты» \
            (macOS 26) или откройте Центр уведомлений → найдите DeepSeek Stats.
            """,
            .uk: """
            Клікніть правою кнопкою на робочому столі → «Налаштувати віджети» \
            (macOS 26) або відкрийте Центр сповіщень → знайдіть DeepSeek Stats.
            """,
            .zh: """
            右键点击桌面 → 「编辑小组件」(macOS 26)，或打开通知中心 → \
            找到 DeepSeek Stats。
            """
        ],
        .gallery: [
            .en: "Gallery", .ru: "Превью", .uk: "Прев'ю", .zh: "预览"
        ],
        .openUsage: [
            .en: "Open platform.deepseek.com/usage",
            .ru: "Открыть platform.deepseek.com/usage",
            .uk: "Відкрити platform.deepseek.com/usage",
            .zh: "打开 platform.deepseek.com/usage"
        ],
        .quit: [
            .en: "Quit", .ru: "Выход", .uk: "Вийти", .zh: "退出"
        ],
        .updatedAt: [
            .en: "Updated", .ru: "Обновлено", .uk: "Оновлено", .zh: "更新于"
        ]
    ]
}
