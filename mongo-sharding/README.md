# MongoDB Sharding

## Описание

Архитектура MongoDB с шардированием для повышения производительности. Используется конфигурация с двумя шардами, config server и mongos роутером.

## Архитектура

- Config Server - метаданные о шардировании
- Shard1 - первый шард (порт 27018)
- Shard2 - второй шард (порт 27019)
- Mongos - роутер для шардирования (порт 27020)
- API приложение - подключено к mongos

## Быстрый старт

### 1. Запуск проекта

```shell
docker compose up -d
```

Дождитесь инициализации (1-2 минуты), проверьте статус:

```shell
docker compose ps
```

### 2. Инициализация шардирования

```shell
./scripts/init-sharding.sh
```

Скрипт выполняет: добавление шардов, включение шардирования, создание индекса, заполнение БД (1000 документов).

### 3. Проверка работы

```bash
curl http://localhost:8080/
```

## Скрипты автоматизации

### init-sharding.sh

Инициализирует шардирование: добавляет шарды в кластер, включает шардирование для БД `somedb`, создает индекс, шардирует коллекцию `helloDoc`, заполняет БД данными.

**Ожидаемый результат:** оба шарда добавлены, шардирование включено, ≥ 1000 документов.

### mongo-init.sh

Заполняет БД тестовыми данными (1000 документов). Автоматически вызывается в `init-sharding.sh`.

## Тестирование

Выполните скрипт инициализации:

```shell
./scripts/init-sharding.sh
```

**Ожидаемый результат:**
- Оба шарда добавлены в кластер
- Шардирование включено для БД `somedb`
- Коллекция `helloDoc` зашардирована
- В базе данных ≥ 1000 документов

## Ручная настройка (надеюсь не понадобится)

### Настройка шардирования

```shell
# Добавление шардов
docker compose exec -T mongos mongosh --quiet <<EOF
sh.addShard("shard1/shard1:27018")
sh.addShard("shard2/shard2:27019")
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
