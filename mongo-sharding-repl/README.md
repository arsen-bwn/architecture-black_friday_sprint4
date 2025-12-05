# MongoDB Sharding с Репликацией

## Описание

Архитектура MongoDB с шардированием и репликацией. Каждый шард состоит из 3 реплик (1 primary + 2 secondary) для повышения отказоустойчивости.

## Архитектура

- Config Server - метаданные о шардировании
- Shard1 Replica Set - 3 реплики (shard1-1, shard1-2, shard1-3)
- Shard2 Replica Set - 3 реплики (shard2-1, shard2-2, shard2-3)
- Mongos - роутер для шардирования (порт 27020)
- API приложение - подключено к mongos

## Быстрый старт

### 1. Запуск проекта

```shell
docker compose up -d
```

Дождитесь инициализации (2-3 минуты), проверьте статус:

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
```

## Скрипты автоматизации

### init-sharding.sh

Инициализирует шардирование: добавляет шарды в кластер, включает шардирование для БД `somedb`, создает индекс, шардирует коллекцию `helloDoc`, заполняет БД данными.

### check-replication.sh

Проверяет репликацию и количество документов. Выводит статус репликации для обоих шардов, количество реплик и документов.

**Ожидаемый результат:** по 3 реплики для каждого шарда, ≥ 1000 документов.

### mongo-init.sh

Заполняет БД тестовыми данными (1000 документов). Автоматически вызывается в `init-sharding.sh`.

## Тестирование

Выполните скрипты по порядку:

```shell
./scripts/init-sharding.sh
./scripts/check-replication.sh
```

**Ожидаемый результат:**
- Оба шарда добавлены, шардирование включено, ≥ 1000 документов
- По 3 реплики для каждого шарда, все в состоянии `health: 1`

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

### Статус шардирования

```shell
docker compose exec -T mongos mongosh --quiet <<EOF
sh.status()
EOF
```

## Доступные эндпоинты

- http://localhost:8080/ - информация о топологии
- http://localhost:8080/docs - Swagger документация
- http://localhost:8080/helloDoc/users - список пользователей
- http://localhost:8080/helloDoc/count - количество документов

## Остановка

```shell
docker compose down        # остановка
docker compose down -v    # остановка и удаление данных
```
