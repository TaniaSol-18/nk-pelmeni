#!/bin/bash
echo "=== Скачиваю картинки пельменной ==="

# Базовый URL откуда качать
BASE_URL="https://res.cloudinary.com/sugrobov/image/upload/v1651932687/repos/momos/"

# Список всех 14 картинок (уникальные имена из store.go)
IMAGES=(
  "8dee5a92281746aa887d6f19cf9fdcc7.jpg"   # Пельмени (1) и Вонтоны (9)
  "50b583271fa0409fb3d8ffc5872e99bb.jpg"   # Хинкали (2) и Баоцзы (10)
  "8b50f76f514a4ccaaacdcb832a1b3a2f.jpg"   # Манты (3) и Кундюмы (11)
  "788c073d83c14b3fa00675306dfb32b5.jpg"   # Буузы (4) и Курзе (12)
  "32cc88a33c3243a6a8838c034878c564.jpg"   # Цзяоцзы (5)
  "7685ad7e9e634a58a4c29120ac5a5ee1.jpg"   # Гедза (6) и Бораки (13)
  "4bdaeab0ee1842dc888d87d4a435afdd.jpg"   # Дим-самы (7) и Равиоли (14)
  "f64dcea998e34278a0006e0a2b104710.jpg"   # Момо (8)
)

# Качаем каждую картинку
for IMG in "${IMAGES[@]}"; do
  echo "Скачиваю: $IMG"
  curl -s -o "$IMG" "${BASE_URL}${IMG}"
  
  # Проверяем что скачалось
  if [ -f "$IMG" ]; then
    echo "  ✅ Успешно (размер: $(du -h "$IMG" | cut -f1))"
  else
    echo "  ❌ Ошибка скачивания"
  fi
done

echo "=== Все картинки скачаны ==="
echo "Количество файлов: $(ls -1 *.jpg 2>/dev/null | wc -l)"
