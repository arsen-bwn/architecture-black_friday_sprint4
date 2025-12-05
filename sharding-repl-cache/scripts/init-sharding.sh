#!/bin/bash

echo "Добавление шардов в кластер..."
docker compose exec -T mongos mongosh --quiet <<EOF
sh.addShard("shard1/shard1-1:27018")
sh.addShard("shard2/shard2-1:27019")
EOF

echo "Включение шардирования для БД somedb..."
docker compose exec -T mongos mongosh --quiet <<EOF
sh.enableSharding("somedb")
EOF

echo "Создание индекса для shard key..."
docker compose exec -T mongos mongosh --quiet <<EOF
use somedb
db.helloDoc.createIndex({name: 1})
EOF

echo "Включение шардирования для коллекции helloDoc..."
docker compose exec -T mongos mongosh --quiet <<EOF
sh.shardCollection("somedb.helloDoc", {name: 1})
EOF

echo "Заполнение базы данных..."
docker compose exec -T mongos mongosh --quiet <<EOF
use somedb
for(var i = 0; i < 1000; i++) {
  db.helloDoc.insertOne({age: i, name: "ly" + i})
}
EOF

echo "Проверка статуса шардирования..."
docker compose exec -T mongos mongosh --quiet <<EOF
sh.status()
EOF

echo "Инициализация завершена!"
