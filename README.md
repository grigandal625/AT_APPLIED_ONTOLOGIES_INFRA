# AT_APPLIED_ONTOLOGIES_INFRA

Инфраструктура Docker Compose для инструментальных средств поддержки
построения прикладных онтологий курсов/дисциплин.

## Состав

Инфраструктурные сервисы:

- `at_postgres` — PostgreSQL с init-скриптом, создающим нужные БД;
- `at_rabbitmq` — RabbitMQ (AMQP + management UI);
- `at_queue` — брокер сообщений поверх RabbitMQ;
- `at_user_ng` — микросервис пользователей и авторизации `AT_USER_NG`
  (`AuthWorker`).

Серверные компоненты (Django + adrf + at_queue, миграции выполняются при
старте):

| Сервис | Компонент | Назначение |
|---|---|---|
| `at_ontology` | AT-ONTOLOGY | базовый сервис управления онтологиями и моделями онтологий |
| `at_ontology_structure` | F_s | структура курса/дисциплины |
| `at_ontology_questions` | F_q | формирование заданий |
| `at_ontology_competencies` | F_k | модель целевых компетенций |
| `at_ontology_competence_links` | F_kr | связи компетенций с элементами курса |
| `at_ontology_repertory_grids` | F_am | метод репертуарных решёток |

Фронтенды (готовые образы из Docker Hub, образы из Makefile каждого
клиентского проекта):

| Сервис | Образ |
|---|---|
| `at_ontology_structure_front` | `grigandal625/at-ontology-structure-front:latest` |
| `at_ontology_questions_front` | `grigandal625/at-ontology-questions-front:latest` |
| `at_ontology_competencies_front` | `grigandal625/at-ontology-competencies-front:latest` |
| `at_ontology_competence_links_front` | `grigandal625/at-ontology-competence-links-front:latest` |
| `at_ontology_repertory_grids_front` | `grigandal625/at-ontology-repertory-grids-front:latest` |
| `at_ontology_front` | `grigandal625/at-ontology-front:latest` |

Сервис `at_ontology_front` — веб-интерфейс базового `AT-ONTOLOGY` (CRUD моделей
онтологий и онтологий, импорт/экспорт YAML и архивов, вход по токену
`AT_USER_NG`). Работает с API `at_ontology` и зависит от его готовности
(`condition: service_healthy`).

Сеть `at_applied_ontologies_net` создаётся Compose автоматически.

`at_ontology` — базовая зависимость всех остальных серверных компонентов:
все они напрямую ожидают его готовности (`condition: service_healthy`).
`at_ontology` стартует первым, применяет основные миграции общей
`ontology`-БД, создаёт суперпользователя Django по переменным
`AT_ONTOLOGY_SUPERUSER_*` (`DJANGO_SUPERUSER_*`) и только после этого запускаются
остальные. Все серверные компоненты получают те же самые
`AT_ONTOLOGY_SUPERUSER_*` в виде `DJANGO_SUPERUSER_*` и создают/используют
этого суперпользователя в своих служебных БД Django.
Порядок запуска компонентов последовательный
(`at_ontology → structure → questions → competencies → competence_links →
repertory_grids`), чтобы избежать одновременного выполнения миграций
`structure`-БД и собственных БД компонентов; повторный `migrate ontology` в
остальных компонентах после `at_ontology` является no-op.

## Базы данных

Создаются скриптом `config/at_postgres/01_init.sql` при первом запуске
PostgreSQL с пустым томом `postgres-data`:

| БД | Назначение |
|---|---|
| `at_ontology` | общая онтологическая БД `AT-ONTOLOGY` и всех компонентов F_s/F_q/F_k/F_kr/F_am (модели и онтологии) |
| `at_ontology_structure` | служебная БД `AT_ONTOLOGY_STRUCTURE`; также `structure`-БД для остальных компонентов |
| `at_ontology_questions` | служебная БД `AT_ONTOLOGY_QUESTIONS` |
| `at_ontology_competencies` | служебная БД `AT_ONTOLOGY_COMPETENCIES` |
| `at_ontology_competence_links` | служебная БД `AT_ONTOLOGY_COMPETENCE_LINKS` |
| `at_ontology_repertory_grids` | служебная БД `AT_ONTOLOGY_REPERTORY_GRIDS` |
| `at_user_ng` | БД сервиса пользователей и авторизации `AT_USER_NG` |

## Порты на хосте

| Сервис | Переменная | Порт |
|---|---|---|
| PostgreSQL | `AT_POSTGRES_DB_PORT` | 16100 |
| `at_ontology` (AT-ONTOLOGY) API | `AT_ONTOLOGY_PORT` | 16107 |
| `at_ontology_structure` API | `AT_ONTOLOGY_STRUCTURE_PORT` | 16101 |
| `at_ontology_questions` API | `AT_ONTOLOGY_QUESTIONS_PORT` | 16102 |
| `at_ontology_competencies` API | `AT_ONTOLOGY_COMPETENCIES_PORT` | 16103 |
| `at_ontology_competence_links` API | `AT_ONTOLOGY_COMPETENCE_LINKS_PORT` | 16104 |
| `at_ontology_repertory_grids` API | `AT_ONTOLOGY_REPERTORY_GRIDS_PORT` | 16105 |
| `at_user_ng` API | `AT_USER_NG_SERVER_PORT` | 16106 |
| Фронтенд F_s | `AT_ONTOLOGY_STRUCTURE_FRONT_PORT` | 16111 |
| Фронтенд F_q | `AT_ONTOLOGY_QUESTIONS_FRONT_PORT` | 16112 |
| Фронтенд F_k | `AT_ONTOLOGY_COMPETENCIES_FRONT_PORT` | 16113 |
| Фронтенд F_kr | `AT_ONTOLOGY_COMPETENCE_LINKS_FRONT_PORT` | 16114 |
| Фронтенд F_am | `AT_ONTOLOGY_REPERTORY_GRIDS_FRONT_PORT` | 16115 |
| Фронтенд AT-ONTOLOGY | `AT_ONTOLOGY_FRONT_PORT` | 16116 |
| RabbitMQ AMQP | `RABBITMQ_PORT` | 16200 |
| RabbitMQ management UI | `RABBITMQ_UI_PORT` | 16201 |
| `at_queue` debugger | `AT_QUEUE_DEBUGGER_PORT` | 16300 |

Все порты публикуются на хост и уникальны в пределах инфраструктуры.
Фронтенды получают `API_PORT` соответствующего backend-сервиса; `API_HOST`
и `API_PROTOCOL` не задаются — клиент по умолчанию использует хост и схему
страницы браузера.

## Запуск

```bash
cp .env.sample .env   # или добавьте новые переменные в существующий .env
docker compose config -q
docker compose up -d --build
```

Перед запуском убедитесь, что в локальном `.env` есть
`AT_ONTOLOGY_FRONT_PORT=16116` (см. `.env.sample`) и что образ
`grigandal625/at-ontology-front:latest` доступен в реестре (собрать и
опубликовать: `cd ../AT_ONTOLOGY_FRONT && make build && make push`) или
собран локально. Серверный образ `at_ontology` собирается из репозитория
`AT_ONTOLOGY`; после обновления его кода выполните
`docker compose build at_ontology && docker compose up -d at_ontology`.

Доступ к сервисам после запуска (значения портов — из `.env`):

- `AT-ONTOLOGY` API/Swagger: `http://localhost:16107/api/swagger/`;
- Django admin: `http://localhost:16107/admin/`;
- веб-интерфейс `AT_ONTOLOGY_FRONT`: `http://localhost:16116/`
  (страница токена: `/token`).

Проверка:

```bash
docker compose ps
docker compose logs --tail=100 <service>
```

Обновление фронтенда `at_ontology_front`:

```bash
docker compose pull at_ontology_front
docker compose up -d at_ontology_front
```

## Переменные окружения

Полный список — в `.env.sample`. Парольные значения и `SECRET_KEY` для
локального контура заданы как dev-значения; реальные секреты в репозиторий
не коммитятся.

Для `at_ontology_front` передаются только `PORT` и `API_PORT` (равен хост-порту
`AT_ONTOLOGY_PORT`); `API_HOST` и `API_PROTOCOL` не задаются — клиент
использует хост и схему страницы браузера.
