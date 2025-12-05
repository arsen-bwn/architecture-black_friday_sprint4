# MongoDB Sharding с Репликацией и Кешированием

## Описание

Архитектура MongoDB с шардированием, репликацией и кешированием. Каждый шард состоит из 3 реплик (1 primary + 2 secondary). Redis используется для кеширования.
Схема 3 из файла [схемы](../Shems/scheme.drawio)


## Архитектура

- Config Server - метаданные о шардировании
- Shard1 Replica Set - 3 реплики (shard1-1, shard1-2, shard1-3)
- Shard2 Replica Set - 3 реплики (shard2-1, shard2-2, shard2-3)
- Mongos - роутер для шардирования (порт 27020)
- Redis - кеш (порт 6379)
- API приложение - подключено к mongos и Redis

## Быстрый старт

### 1. Запуск проекта

(Работаем из директории sharding-repl-cache)
```shell
docker compose up -d
```

Дождитесь инициализации (примерно пару минут), проверьте статус:

```shell
docker compose ps
```

### 2. Инициализация шардирования

```shell
./scripts/init-sharding.sh
```

Скрипт выполняет: добавление шардов, включение шардирования, создание индекса, заполнение БД (1000 документов).

### 3. Проверка работы

```shell
./scripts/check-replication.sh
./scripts/test-cache.sh
```

## Скрипты автоматизации

### init-sharding.sh

Инициализирует шардирование: добавляет шарды в кластер, включает шардирование для БД `somedb`, создает индекс, шардирует коллекцию `helloDoc`, заполняет БД данными.

### check-replication.sh

Проверяет репликацию и количество документов. Выводит статус репликации для обоих шардов, количество реплик и документов.

**Ожидаемый результат:** по 3 реплики для каждого шарда, ≥ 1000 документов.

### test-cache.sh

Тестирует производительность кеширования. Выполняет 3 запроса к `/helloDoc/users`, проверяет наличие кеша в Redis.

**Ожидаемый результат:** первый запрос >1 сек, последующие <100мс, ключи кеша в Redis, `cache_enabled: true` в API.

### mongo-init.sh

Заполняет БД тестовыми данными (1000 документов). Автоматически вызывается в `init-sharding.sh`.

## Тестирование

Выполните скрипты по порядку:

```shell
./scripts/init-sharding.sh
./scripts/check-replication.sh
./scripts/test-cache.sh
```

**Ожидаемый результат:**
- Оба шарда добавлены, шардирование включено, ≥ 1000 документов
- По 3 реплики для каждого шарда, все в состоянии `health: 1`
- Второй запрос <100мс, кеш в Redis, `cache_enabled: true`

## Ручная настройка (надеюсь не понадобится)

### Проверка репликации

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.status()
EOF
```

### Настройка шардирования

```shell
# Добавление шардов
docker compose exec -T mongos mongosh --quiet <<EOF
sh.addShard("shard1/shard1-1:27018")
sh.addShard("shard2/shard2-1:27019")
EOF
# Включение шардирования
docker compose exec -T mongos mongosh --quiet <<EOF
sh.enableSharding("somedb")
use somedb
db.helloDoc.createIndex({name: 1})
sh.shardCollection("somedb.helloDoc", {name: 1})
EOF
```

## Проверка работы

### Количество документов

```shell
docker compose exec -T mongos mongosh --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF
```

### Статус репликации

```shell
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.status().members.length
EOF
```

Ожидаемый результат: `3` для каждого шарда.

### Проверка кеширования

```bash
# Первый запрос
time curl -s http://localhost:8080/helloDoc/users > /dev/null
# Второй запрос (из кеша, смотрим за временем выполнения)
time curl -s http://localhost:8080/helloDoc/users > /dev/null
```

Второй запрос должен выполняться <100мс.

## Доступные эндпоинты

- http://localhost:8080/ - информация о топологии
- http://localhost:8080/docs - Swagger документация
- http://localhost:8080/helloDoc/users - список пользователей (с кешированием)
- http://localhost:8080/helloDoc/count - количество документов

## Остановка / остановка и удаление после тестирования

```shell
docker compose down        # остановка
docker compose down -v    # остановка и удаление данных
```

