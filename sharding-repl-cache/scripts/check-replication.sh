#!/bin/bash

echo "=== Проверка репликации Shard1 ==="
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.status()
EOF

echo ""
echo "=== Проверка репликации Shard2 ==="
docker compose exec -T shard2-1 mongosh --port 27019 --quiet <<EOF
rs.status()
EOF

echo ""
echo "=== Количество реплик Shard1 ==="
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
rs.status().members.length
EOF

echo ""
echo "=== Количество реплик Shard2 ==="
docker compose exec -T shard2-1 mongosh --port 27019 --quiet <<EOF
rs.status().members.length
EOF

echo ""
echo "=== Количество документов на Shard1 ==="
docker compose exec -T shard1-1 mongosh --port 27018 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo ""
echo "=== Количество документов на Shard2 ==="
docker compose exec -T shard2-1 mongosh --port 27019 --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

echo ""
echo "=== Общее количество документов через mongos ==="
docker compose exec -T mongos mongosh --quiet <<EOF
use somedb
db.helloDoc.countDocuments()
EOF

