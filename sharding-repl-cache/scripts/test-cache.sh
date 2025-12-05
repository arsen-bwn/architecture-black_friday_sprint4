#!/bin/bash

echo "=== Тест производительности кеширования ==="
echo ""
echo "Первый запрос (без кеша, данные из MongoDB):"
time curl -s http://localhost:8080/helloDoc/users > /dev/null

echo ""
echo "Ожидание 2 секунды..."
sleep 2

echo ""
echo "Второй запрос (из кеша Redis):"
time curl -s http://localhost:8080/helloDoc/users > /dev/null

echo ""
echo "Третий запрос (из кеша Redis):"
time curl -s http://localhost:8080/helloDoc/users > /dev/null

echo ""
echo "=== Проверка кеша в Redis ==="
docker compose exec -T redis redis-cli <<EOF
KEYS api:cache:*
EOF

echo ""
echo "=== Статус кеширования через API ==="
curl -s http://localhost:8080/ | python3 -m json.tool | grep -A 2 "cache_enabled"

