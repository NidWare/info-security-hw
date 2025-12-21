# Secure Portal - Домашнее задание 13-14

## 📋 Описание проекта

Защищённое веб-приложение на Java Spring с аутентификацией через Keycloak, NGINX reverse proxy с mTLS и полной защитой от CSRF/CORS атак.

### Технологический стек

- **Backend**: Java 17, Spring Boot 3.2, Spring Security
- **Authentication**: Keycloak 23.0 (OAuth2 / OIDC)
- **Database**: PostgreSQL 15
- **Reverse Proxy**: NGINX с mTLS
- **Containerization**: Docker & Docker Compose

---

## 🏗️ Архитектура

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Browser                          │
│                    (with client certificate)                    │
└─────────────────────────────┬───────────────────────────────────┘
                              │ HTTPS + mTLS
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                         NGINX (443)                             │
│              ┌─────────────────────────────────┐                │
│              │  • TLS termination              │                │
│              │  • mTLS client verification     │                │
│              │  • Certificate DN logging       │                │
│              │  • Reverse proxy                │                │
│              └─────────────────────────────────┘                │
│  example.com    api.example.com    auth.example.com             │
└───────┬────────────────┬─────────────────┬──────────────────────┘
        │                │                 │
        ▼                ▼                 ▼
┌───────────────┐ ┌──────────────┐ ┌───────────────────┐
│  Spring Boot  │ │  Spring API  │ │     Keycloak      │
│   App (8080)  │ │   Endpoints  │ │      (8080)       │
│               │ │              │ │                   │
│ • Home page   │ │ • /api/*     │ │ • OAuth2/OIDC     │
│ • Dashboard   │ │ • REST API   │ │ • User mgmt       │
│ • Admin panel │ │              │ │ • Role mgmt       │
└───────────────┘ └──────────────┘ └─────────┬─────────┘
                                             │
                                             ▼
                                   ┌───────────────────┐
                                   │    PostgreSQL     │
                                   │     (5432)        │
                                   └───────────────────┘
```

---

## 🚀 Пошаговая инструкция по тестированию

### Предварительные требования

- Docker и Docker Compose
- OpenSSL (обычно предустановлен)
- Браузер (Safari/Chrome/Firefox)
- macOS или Linux

---

## Шаг 1: Подготовка проекта

```bash
# Клонируйте репозиторий (если ещё не сделано)
cd /path/to/info-security-hw

# Дайте права на выполнение скриптам
chmod +x scripts/*.sh
```

---

## Шаг 2: Генерация сертификатов

```bash
./scripts/generate-certs.sh
```

**Что создастся:**
- `nginx/certs/ca.crt` и `ca.key` — корневой CA
- `nginx/certs/server.crt` и `server.key` — сертификат сервера
- `client-certs/client.crt`, `client.key` и `client.p12` — клиентский сертификат

📸 **Скриншот 1**: Результат выполнения скрипта генерации сертификатов

---

## Шаг 3: Настройка /etc/hosts

```bash
sudo ./scripts/setup-hosts.sh
```

Или вручную добавьте в `/etc/hosts`:
```
127.0.0.1 example.com api.example.com auth.example.com
```

Проверьте:
```bash
cat /etc/hosts | grep example
```

---

## Шаг 4: Установка сертификатов (macOS)

### 4.1 Установка CA сертификата в систему

```bash
./scripts/install-ca-macos.sh
```

Введите пароль администратора при запросе.

### 4.2 Установка клиентского сертификата

```bash
./scripts/install-client-cert-macos.sh
```

**Или вручную через Keychain Access:**
1. Откройте "Keychain Access" (Связка ключей)
2. File → Import Items
3. Выберите `nginx/certs/ca.crt` → добавьте в "System" и сделайте "Always Trust"
4. Выберите `client-certs/client.p12` → добавьте в "login", пароль: `changeit`

📸 **Скриншот 2**: CA сертификат в Keychain Access с "Always Trust"

📸 **Скриншот 3**: Клиентский сертификат в Keychain Access

---

## Шаг 5: Запуск приложения

```bash
docker compose up -d
```

Дождитесь запуска всех сервисов (2-3 минуты):
```bash
docker compose logs -f
```

Проверьте статус:
```bash
docker compose ps
```

Все сервисы должны быть в статусе "healthy" или "running".

📸 **Скриншот 4**: Результат `docker compose ps` со всеми работающими сервисами

---

## Шаг 6: Проверка mTLS (403 без сертификата)

### 6.1 Проверка БЕЗ клиентского сертификата

Откройте новое окно браузера в режиме инкогнито (без установленного сертификата) или используйте curl:

```bash
curl -k https://example.com
```

**Ожидаемый результат:** Ошибка 403 Forbidden

📸 **Скриншот 5**: Ошибка 403 при обращении без клиентского сертификата

### 6.2 Проверка С клиентским сертификатом

Откройте браузер (Safari/Chrome) и перейдите на:
```
https://example.com
```

Браузер запросит выбор сертификата — выберите "Test User".

📸 **Скриншот 6**: Диалог выбора клиентского сертификата в браузере

📸 **Скриншот 7**: Главная страница приложения (без ошибок сертификата!)

---

## Шаг 7: Регистрация нового пользователя

1. На главной странице нажмите **"Войти"** или **"Начать работу"**
2. Вы будете перенаправлены на Keycloak
3. Нажмите **"Register"** внизу формы входа

📸 **Скриншот 8**: Страница входа Keycloak

4. Заполните форму регистрации:
   - Username: `newuser`
   - Email: `newuser@example.com`
   - First Name: `New`
   - Last Name: `User`
   - Password: `newuser123`

📸 **Скриншот 9**: Форма регистрации в Keycloak

5. После регистрации вы автоматически войдёте в систему

📸 **Скриншот 10**: Личный кабинет (Dashboard) нового пользователя

---

## Шаг 8: Проверка доступа к админ-панели (обычный пользователь)

1. Будучи залогиненным как `newuser`, попробуйте перейти на:
```
https://example.com/admin
```

**Ожидаемый результат:** Ошибка 403 - Access Denied

📸 **Скриншот 11**: Ошибка доступа к админ-панели для обычного пользователя

---

## Шаг 9: Назначение роли администратора в Keycloak

1. Откройте Keycloak Admin Console:
```
https://auth.example.com
```

2. Войдите:
   - Username: `admin`
   - Password: `admin123`

📸 **Скриншот 12**: Страница входа в Keycloak Admin Console

3. Выберите realm **"secure-portal"** (выпадающий список слева вверху)

4. Перейдите в **Users** (левое меню)

📸 **Скриншот 13**: Список пользователей в Keycloak

5. Найдите и кликните на пользователя `newuser`

6. Перейдите на вкладку **"Role mapping"**

7. Нажмите **"Assign role"**

8. Выберите роль **"admin"** и нажмите **"Assign"**

📸 **Скриншот 14**: Назначение роли admin пользователю

📸 **Скриншот 15**: Пользователь с назначенной ролью admin

---

## Шаг 10: Проверка админ-панели после назначения роли

1. Вернитесь в приложение и выйдите из системы (кнопка "Выйти")

2. Войдите заново как `newuser` (с паролем `newuser123`)

3. Теперь перейдите на:
```
https://example.com/admin
```

📸 **Скриншот 16**: Административная панель (доступна после назначения роли!)

4. Проверьте страницу управления пользователями:
```
https://example.com/admin/users
```

📸 **Скриншот 17**: Страница управления пользователями в админ-панели

---

## Шаг 11: Проверка логов NGINX с DN сертификата

```bash
docker compose exec nginx cat /var/log/nginx/app_access.log
```

📸 **Скриншот 18**: Логи NGINX с SSL_CLIENT_S_DN

**Пример записи:**
```
192.168.65.1 - - [21/Dec/2024:12:00:00 +0000] "GET /dashboard HTTP/1.1" 200 5432 
"https://example.com/" "Mozilla/5.0..." 
SSL_CLIENT_S_DN="/C=RU/ST=Moscow/L=Moscow/O=Secure Portal/OU=Users/CN=Test User" 
SSL_CLIENT_VERIFY="SUCCESS"
```

---

## Шаг 12: Проверка отсутствия ошибок самоподписанного сертификата

В адресной строке браузера должен быть значок замка без предупреждений.

📸 **Скриншот 19**: Адресная строка с защищённым соединением (без ошибок сертификата)

Кликните на замок для просмотра информации о сертификате.

📸 **Скриншот 20**: Информация о сертификате в браузере

---

## 👥 Тестовые пользователи

| Username | Password | Роли |
|----------|----------|------|
| admin | admin123 | admin, user |
| user | user123 | user |

---

## 🔐 Реализованные функции безопасности

### 1. CSRF Protection

Защита от Cross-Site Request Forgery:
- Cookie-based CSRF токен (`CookieCsrfTokenRepository`)
- Токен включается во все формы и AJAX запросы
- Spring Security автоматически проверяет токен

**Код:** `app/src/main/java/com/security/portal/config/SecurityConfig.java`
```java
.csrf(csrf -> csrf
    .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
)
```

### 2. CORS Policy

Настроенная политика кросс-доменных запросов:
- Разрешённые origins: `https://example.com`, `https://api.example.com`
- Поддерживаемые методы: GET, POST, PUT, DELETE, OPTIONS
- Credentials: enabled

**Код:** `app/src/main/java/com/security/portal/config/SecurityConfig.java`
```java
configuration.setAllowedOrigins(Arrays.asList(
    "https://example.com",
    "https://api.example.com"
));
```

### 3. mTLS (Mutual TLS)

Взаимная аутентификация по сертификатам:
- Сервер проверяет клиентский сертификат
- Без сертификата → 403 Forbidden
- DN сертификата логируется в NGINX

**Код:** `nginx/nginx.conf`
```nginx
ssl_client_certificate /etc/nginx/certs/ca.crt;
ssl_verify_client on;

if ($ssl_client_verify != SUCCESS) {
    return 403;
}
```

### 4. Certificate DN Logging

Логирование информации о сертификате клиента:

**Код:** `nginx/nginx.conf`
```nginx
log_format mtls_format '$remote_addr - $remote_user [$time_local] '
                       '"$request" $status $body_bytes_sent '
                       'SSL_CLIENT_S_DN="$ssl_client_s_dn" '
                       'SSL_CLIENT_VERIFY="$ssl_client_verify"';
```

---

## 📝 Проверка всех требований

| # | Требование | Статус | Где реализовано |
|---|------------|--------|-----------------|
| 1 | Java Spring веб-приложение | ✅ | `app/` |
| 1a | Главная страница (без авторизации) | ✅ | `/home`, `home.html` |
| 1b | Страница регистрации/логина (Keycloak) | ✅ | Keycloak OAuth2 |
| 1c | Страница для авторизованных пользователей | ✅ | `/dashboard`, `/profile` |
| 1d | Страница только для администратора | ✅ | `/admin/*` |
| 2 | Spring Security + Keycloak (user/admin) | ✅ | `SecurityConfig.java` |
| 3 | Docker Compose (одна команда для запуска) | ✅ | `docker-compose.yml` |
| 4 | Демонстрация в README со скриншотами | ✅ | Этот файл |
| 5 | CSRF Protection | ✅ | `SecurityConfig.java` |
| 6 | CORS Policy | ✅ | `SecurityConfig.java` |
| 7 | NGINX reverse proxy (example.com / api.example.com) | ✅ | `nginx/nginx.conf` |
| 8 | mTLS с CA для клиентов (403 без сертификата) | ✅ | `nginx/nginx.conf` |
| 9 | Логирование $ssl_client_s_dn | ✅ | `nginx/nginx.conf` |
| 10 | Клиентский сертификат, доверие CA, без ошибок | ✅ | `scripts/generate-certs.sh` |

---

## 🔧 Структура проекта

```
info-security-hw/
├── app/                          # Spring Boot приложение
│   ├── src/
│   │   └── main/
│   │       ├── java/
│   │       │   └── com/security/portal/
│   │       │       ├── config/
│   │       │       │   └── SecurityConfig.java    # Spring Security + CSRF + CORS
│   │       │       ├── controller/
│   │       │       │   ├── HomeController.java     # /, /dashboard, /profile
│   │       │       │   ├── AdminController.java    # /admin/*
│   │       │       │   └── ApiController.java      # /api/*
│   │       │       └── SecurePortalApplication.java
│   │       └── resources/
│   │           ├── templates/
│   │           │   ├── home.html           # Лендинг
│   │           │   ├── dashboard.html      # Личный кабинет
│   │           │   ├── profile.html        # Профиль
│   │           │   └── admin/
│   │           │       ├── dashboard.html  # Админ-панель
│   │           │       ├── users.html      # Управление пользователями
│   │           │       └── settings.html   # Настройки
│   │           └── application.yml
│   ├── pom.xml
│   └── Dockerfile
├── nginx/
│   ├── nginx.conf                # NGINX с mTLS
│   └── certs/                    # Сертификаты сервера и CA
├── keycloak/
│   └── realm-export.json         # Преднастроенный realm
├── scripts/
│   ├── generate-certs.sh         # Генерация сертификатов
│   ├── setup-hosts.sh            # Настройка /etc/hosts
│   ├── install-ca-macos.sh       # Установка CA на macOS
│   └── install-client-cert-macos.sh
├── client-certs/                 # Клиентские сертификаты (создаётся скриптом)
├── screenshots/                  # Скриншоты для отчёта
├── docker-compose.yml
└── README.md
```

---

## 🛠️ Полезные команды

```bash
# Запуск
docker compose up -d

# Остановка
docker compose down

# Просмотр логов
docker compose logs -f

# Логи конкретного сервиса
docker compose logs -f app
docker compose logs -f keycloak
docker compose logs -f nginx

# Логи NGINX с DN сертификатов
docker compose exec nginx cat /var/log/nginx/app_access.log

# Перезапуск NGINX
docker compose restart nginx

# Пересборка приложения
docker compose up -d --build app

# Полная очистка
docker compose down -v
```

---

## ❓ Возможные проблемы

### 1. Keycloak не запускается
Подождите 2-3 минуты, он долго инициализируется. Проверьте логи:
```bash
docker compose logs -f keycloak
```

### 2. Ошибка "Issuer mismatch"
Убедитесь, что в `/etc/hosts` добавлены записи:
```
127.0.0.1 example.com api.example.com auth.example.com
```

### 3. Браузер не запрашивает сертификат
- Закройте все окна браузера и откройте заново
- Проверьте, что сертификат установлен в Keychain Access
- Попробуйте другой браузер (Safari работает лучше всего на macOS)

### 4. Ошибка 403 даже с сертификатом
Проверьте, что клиентский сертификат подписан правильным CA:
```bash
openssl verify -CAfile nginx/certs/ca.crt client-certs/client.crt
```

---

## 📄 Лицензия

MIT License

---

## 👤 Автор

Домашнее задание по курсу "Информационная безопасность"  
Недели 13-14
