# Этап сборки
FROM node:16-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .

# Устанавливаем переменные окружения для сборки
ENV NODE_ENV=production
ENV VUE_APP_API_URL=http://localhost:8081

# Собираем приложение
RUN npm run build

# Проверяем что собралось (для отладки)
RUN echo "Build structure:" && \
    ls -la /app/dist/ && \
    echo "=== Содержимое dist ===" && \
    find /app/dist -type f | head -30

# Этап production с Nginx
FROM nginx:alpine

# Копируем собранное приложение
COPY --from=builder /app/dist /usr/share/nginx/html

# Проверяем, что скопировалось
RUN echo "=== Проверка в Nginx ===" && \
    ls -la /usr/share/nginx/html/ && \
    echo "=== Первые 10 строк index.html ===" && \
    head -10 /usr/share/nginx/html/index.html

# Создаем конфигурацию nginx без проксирования на бекенд
RUN echo 'server {\
    listen 80;\
    server_name localhost;\
    root /usr/share/nginx/html;\
    index index.html;\
    \
    # SPA routing - все запросы на index.html\
    location / {\
        try_files $uri $uri/ /index.html;\
    }\
    \
    # Кэширование статики\
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {\
        expires 1y;\
        add_header Cache-Control "public, immutable";\
    }\
}' > /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
