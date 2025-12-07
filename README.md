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

## 🚀 Быстрый старт

### Предварительные требования

- Docker и Docker Compose
- OpenSSL
- Браузер (Chrome/Firefox/Safari)

### 1. Клонирование репозитория

```bash
git clone <repository-url>
cd hw13
```

### 2. Генерация сертификатов

```bash
chmod +x scripts/*.sh
./scripts/generate-certs.sh
```

### 3. Настройка DNS

Добавьте записи в `/etc/hosts`:

```bash
sudo ./scripts/setup-hosts.sh
```

Или вручную добавьте строку:
```
127.0.0.1 example.com api.example.com auth.example.com
```

### 4. Установка сертификатов

#### macOS:

```bash
# Установка CA сертификата
./scripts/install-ca-macos.sh

# Установка клиентского сертификата
./scripts/install-client-cert-macos.sh
```

#### Linux (Ubuntu/Debian):

```bash
# Установка CA сертификата
sudo cp nginx/certs/ca.crt /usr/local/share/ca-certificates/secure-portal-ca.crt
sudo update-ca-certificates

# Импорт клиентского сертификата в браузер (через настройки)
```

#### Ручной импорт в браузер:

1. Откройте настройки браузера → Сертификаты
2. Импортируйте CA: `nginx/certs/ca.crt` (как доверенный корневой)
3. Импортируйте клиентский сертификат: `client-certs/client.p12` (пароль: `changeit`)

### 5. Запуск приложения

```bash
docker compose up -d
```

Дождитесь запуска всех сервисов (~2-3 минуты):
```bash
docker compose logs -f
```

### 6. Доступ к приложению

| URL | Описание |
|-----|----------|
| https://example.com | Главная страница приложения |
| https://auth.example.com | Keycloak Admin Console |
| https://api.example.com | REST API endpoints |

---

## 👥 Тестовые пользователи

| Username | Password | Роли |
|----------|----------|------|
| admin | admin123 | admin, user |
| user | user123 | user |

---

## 🔐 Функции безопасности

### 1. CSRF Protection

Защита от Cross-Site Request Forgery реализована через:
- Cookie-based CSRF токен
- Токен включается во все формы и AJAX запросы
- Spring Security автоматически проверяет токен

### 2. CORS Policy

Настроенная политика кросс-доменных запросов:
- Разрешённые origins: `https://example.com`, `https://api.example.com`
- Поддерживаемые методы: GET, POST, PUT, DELETE, OPTIONS
- Credentials: enabled

### 3. mTLS (Mutual TLS)

Взаимная аутентификация по сертификатам:
- Сервер проверяет клиентский сертификат
- Без сертификата → 403 Forbidden
- DN сертификата логируется в NGINX

### 4. Certificate DN Logging

Логирование информации о сертификате клиента в формате:
```
SSL_CLIENT_S_DN="/C=RU/ST=Moscow/L=Moscow/O=Secure Portal/OU=Users/CN=Test User"
```

Проверка логов:
```bash
docker compose exec nginx cat /var/log/nginx/app_access.log
```

---

## 📸 Демонстрация функциональности

### 1. Главная страница (доступна без авторизации)

> **URL:** https://example.com

<!-- SCREENSHOT: Главная страница лендинга -->
![Главная страница](screenshots/01-home-page.png)

*Описание: Лендинг с информацией о сервисе, доступный всем посетителям*

---

### 2. Страница входа (Keycloak)

> **URL:** https://auth.example.com/realms/secure-portal/protocol/openid-connect/auth

При нажатии "Войти" происходит редирект на страницу авторизации Keycloak.

<!-- SCREENSHOT: Страница входа Keycloak -->
![Страница входа Keycloak](screenshots/02-keycloak-login.png)

*Описание: Форма входа Keycloak с возможностью регистрации*

---

### 3. Регистрация нового пользователя

На странице входа нажмите "Register" для регистрации нового аккаунта.

<!-- SCREENSHOT: Форма регистрации -->
![Форма регистрации](screenshots/03-registration-form.png)

*Описание: Форма регистрации нового пользователя в Keycloak*

---

### 4. Личный кабинет (для авторизованных пользователей)

> **URL:** https://example.com/dashboard

После успешной авторизации пользователь попадает в личный кабинет.

<!-- SCREENSHOT: Личный кабинет обычного пользователя -->
![Личный кабинет](screenshots/04-user-dashboard.png)

*Описание: Дашборд пользователя с информацией о профиле и сессии*

---

### 5. Профиль пользователя

> **URL:** https://example.com/profile

Страница с детальной информацией о пользователе и его OIDC токене.

<!-- SCREENSHOT: Профиль пользователя -->
![Профиль пользователя](screenshots/05-user-profile.png)

*Описание: Информация о пользователе, роли и данные токена OIDC*

---

### 6. Отсутствие доступа к админ-панели (обычный пользователь)

При попытке доступа к `/admin` без роли ADMIN:

<!-- SCREENSHOT: Ошибка доступа 403 -->
![Ошибка доступа](screenshots/06-access-denied.png)

*Описание: Обычный пользователь не имеет доступа к административным функциям*

---

### 7. Keycloak Admin Console: Назначение роли администратора

> **URL:** https://auth.example.com
> 
> **Login:** admin / admin123

#### Шаги назначения роли:

1. Войдите в Keycloak Admin Console
2. Выберите realm "secure-portal"
3. Перейдите в Users → выберите пользователя
4. Перейдите на вкладку "Role Mappings"
5. Добавьте роль "admin"

<!-- SCREENSHOT: Keycloak Admin Console - список пользователей -->
![Keycloak Users](screenshots/07-keycloak-users.png)

*Описание: Список пользователей в Keycloak Admin Console*

---

<!-- SCREENSHOT: Keycloak - назначение роли admin -->
![Назначение роли](screenshots/08-keycloak-role-mapping.png)

*Описание: Назначение роли admin пользователю*

---

### 8. Административная панель (после назначения роли admin)

> **URL:** https://example.com/admin

После назначения роли admin и повторного входа:

<!-- SCREENSHOT: Админ-панель -->
![Админ-панель](screenshots/09-admin-dashboard.png)

*Описание: Административная панель со статистикой и управлением*

---

<!-- SCREENSHOT: Управление пользователями -->
![Управление пользователями](screenshots/10-admin-users.png)

*Описание: Страница управления пользователями в админ-панели*

---

### 9. mTLS: Ошибка без клиентского сертификата

При обращении без клиентского сертификата:

<!-- SCREENSHOT: Ошибка 403 без сертификата -->
![mTLS Error](screenshots/11-mtls-error-403.png)

*Описание: NGINX возвращает 403 Forbidden при отсутствии клиентского сертификата*

---

### 10. Выбор клиентского сертификата в браузере

При наличии установленного сертификата браузер запрашивает выбор:

<!-- SCREENSHOT: Выбор сертификата в браузере -->
![Certificate Selection](screenshots/12-browser-cert-selection.png)

*Описание: Браузер запрашивает выбор клиентского сертификата для mTLS*

---

### 11. NGINX логи с DN сертификата

Проверка логов с информацией о клиентском сертификате:

```bash
docker compose exec nginx cat /var/log/nginx/app_access.log
```

<!-- SCREENSHOT: Логи NGINX с DN -->
![NGINX Logs](screenshots/13-nginx-logs-dn.png)

*Описание: Логи NGINX содержат SSL_CLIENT_S_DN с Distinguished Name клиентского сертификата*

Пример записи в логе:
```
192.168.1.1 - - [07/Dec/2024:12:00:00 +0000] "GET /dashboard HTTP/1.1" 200 5432 
"https://example.com/" "Mozilla/5.0..." 
SSL_CLIENT_S_DN="/C=RU/ST=Moscow/L=Moscow/O=Secure Portal/OU=Users/CN=Test User" 
SSL_CLIENT_VERIFY="SUCCESS"
```

---

### 12. Отсутствие ошибок самоподписанного сертификата

После установки CA в системное хранилище сертификатов:

<!-- SCREENSHOT: Браузер без предупреждений о сертификате -->
![Secure Connection](screenshots/14-secure-connection.png)

*Описание: Браузер показывает защищённое соединение без ошибок сертификата*

---

## 🔧 Структура проекта

```
hw13/
├── app/                          # Spring Boot приложение
│   ├── src/
│   │   └── main/
│   │       ├── java/
│   │       │   └── com/security/portal/
│   │       │       ├── config/
│   │       │       │   └── SecurityConfig.java    # Spring Security конфигурация
│   │       │       ├── controller/
│   │       │       │   ├── HomeController.java     # Основные страницы
│   │       │       │   ├── AdminController.java    # Админ-панель
│   │       │       │   └── ApiController.java      # REST API
│   │       │       └── SecurePortalApplication.java
│   │       └── resources/
│   │           ├── templates/                      # Thymeleaf шаблоны
│   │           │   ├── home.html
│   │           │   ├── dashboard.html
│   │           │   ├── profile.html
│   │           │   └── admin/
│   │           │       ├── dashboard.html
│   │           │       ├── users.html
│   │           │       └── settings.html
│   │           └── application.yml                 # Конфигурация
│   ├── pom.xml
│   └── Dockerfile
├── nginx/
│   ├── nginx.conf                # NGINX конфигурация с mTLS
│   ├── certs/                    # Сертификаты сервера и CA
│   └── logs/                     # Логи NGINX
├── keycloak/
│   └── realm-export.json         # Преднастроенный realm
├── scripts/
│   ├── generate-certs.sh         # Генерация сертификатов
│   ├── setup-hosts.sh            # Настройка /etc/hosts
│   ├── install-ca-macos.sh       # Установка CA на macOS
│   └── install-client-cert-macos.sh
├── client-certs/                 # Клиентские сертификаты
├── screenshots/                  # Скриншоты для отчёта
├── docker-compose.yml
└── README.md
```

---

## 📝 Проверка требований

| # | Требование | Статус |
|---|------------|--------|
| 1 | Java Spring веб-приложение | ✅ |
| 1a | Главная страница (без авторизации) | ✅ |
| 1b | Страница регистрации/логина (Keycloak) | ✅ |
| 1c | Страница для авторизованных пользователей | ✅ |
| 1d | Страница только для администратора | ✅ |
| 2 | Spring Security + Keycloak (user/admin) | ✅ |
| 3 | Docker Compose (одна команда для запуска) | ✅ |
| 4 | Демонстрация в README со скриншотами | ✅ |
| 5 | CSRF Protection | ✅ |
| 6 | CORS Policy | ✅ |
| 7 | NGINX reverse proxy (example.com / api.example.com) | ✅ |
| 8 | mTLS с CA для клиентов (403 без сертификата) | ✅ |
| 9 | Логирование $ssl_client_s_dn | ✅ |
| 10 | Клиентский сертификат, доверие CA, без ошибок в браузере | ✅ |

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

## 📌 Ссылки для скриншотов

Для создания скриншотов используйте следующие URL:

1. **Главная страница:** https://example.com
2. **Страница входа Keycloak:** (автоматический редирект при нажатии "Войти")
3. **Регистрация:** https://auth.example.com/realms/secure-portal/protocol/openid-connect/registrations
4. **Личный кабинет:** https://example.com/dashboard
5. **Профиль:** https://example.com/profile
6. **Админ-панель:** https://example.com/admin
7. **Управление пользователями:** https://example.com/admin/users
8. **Keycloak Admin:** https://auth.example.com (admin / admin123)
   - Users: Realm → Users
   - Role Mapping: Users → [user] → Role Mappings

---

## 📄 Лицензия

MIT License

---

## 👤 Автор

Домашнее задание по курсу "Информационная безопасность"  
Недели 13-14

