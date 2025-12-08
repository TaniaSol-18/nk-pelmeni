# Этап сборки
FROM golang:1.21-alpine AS builder

WORKDIR /app

# Копируем файлы модулей
COPY go.mod go.sum ./
RUN go mod download

# Копируем исходный код
COPY . .

# Собираем приложение - указываем правильный путь
RUN CGO_ENABLED=0 GOOS=linux go build -o pelmennaya-app ./cmd/api

# Этап запуска - используем Alpine (проще для отладки)
FROM alpine:3.18

WORKDIR /app

# Копируем только бинарный файл
COPY --from=builder /app/pelmennaya-app .

# Исправьте порт на 8081, так как приложение слушает на 8081
EXPOSE 8081

CMD ["./pelmennaya-app"]
