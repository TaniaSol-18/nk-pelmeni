### nk-pelmeni - Интернет-магазин пельменей

Интернет-магазин пельменей с бэкендом на Go и фронтендом на Vue.js, развернутый в Kubernetes кластере Yandex Cloud с полностью автоматизированным CI/CD пайплайном.

## Приложение доступно по адресу: http://pelmen.solopenkov.ru/catalog

### Что сделано:

  ## Инфраструктура:

    - Создан Kubernetes кластер pelmennaya-cluster в Yandex Cloud

    - Настроена Node Group с 2 узлами (Preemptible для экономии)

    - Создан namespace pelmennaya для изоляции приложения

    - Развернуты все компоненты приложения в Kubernetes

  ## Безопасность:

    - Настроен безопасный доступ GitLab CI/CD к кластеру через Kubernetes Service Account

    - Добавлен kubeconfig в GitLab CI как переменная KUBECONFIG_BASE64

    - Применен принцип минимальных привилегий для Service Account

  ## CI/CD Pipeline:

    - Полностью автоматизированный пайплайн сборки и деплоя

    - Сборка Docker образов через Kaniko

    - Автоматическое развертывание при коммите в ветку

  ### Быстрый старт:

## Локальный запуск

# Бэкенд
```
bash

cd backend
go run ./cmd/api
```

# Фронтенд
```
bash

cd frontend
npm install
npm run serve
```

  ## Структура Kubernetes манифестов

kubernetes/
├── namespace.yaml          # Пространство имен
├── backend/
│   ├── deployment.yaml     # Deployment бэкенда
│   └── service.yaml        # Service бэкенда
├── frontend/
│   ├── deployment.yaml     # Deployment фронтенда
│   └── service.yaml        # Service фронтенда
└── ingress.yaml            # Ingress для доступа извне

## Ручное развертывание

Перед развертыванием приложения создайте namespace:
bash
```
kubectl create namespace pelmennaya
```

## Деплой всех компонентов
```
bash

kubectl apply -f kubernetes/
```

## Деплой отдельных компонентов
```
bash

kubectl apply -f kubernetes/backend/
kubectl apply -f kubernetes/frontend/
kubectl apply -f kubernetes/ingress.yaml
```

### CI/CD Pipeline

## Этапы пайплайна:

    - test - запуск тестов Go

    - build - сборка бэкенда и фронтенда через Kaniko

    - package - подготовка манифестов Kubernetes

    - deploy - деплой в Kubernetes кластер

## Особенности:

    - Запускается автоматически при коммите в ветку

    - Использует раздельные манифесты для бэкенда и фронтенда

    - Автоматически настраивает доступ к кластеру

    - Образы тегируются по хешу коммита ($CI_COMMIT_SHORT_SHA)

### Docker образы:

## Бэкенд

    Исходный код: backend/

    Dockerfile: backend/Dockerfile

    Регистри: $CI_REGISTRY_IMAGE/backend:$CI_COMMIT_SHORT_SHA

## Фронтенд

    Исходный код: frontend/

    Dockerfile: frontend/Dockerfile

    Регистри: $CI_REGISTRY_IMAGE/frontend:$CI_COMMIT_SHORT_SHA

## Версионирование

    Теги образов соответствуют хешу коммита

    Все образы хранятся в GitLab Container Registry

    Автоматическая сборка при каждом коммите

### Настройка доступа CI/CD к Kubernetes
Создание Service Account
```
bash

# Создаем service account в целевом namespace
kubectl create serviceaccount gitlab-ci -n pelmennaya
```

# Предоставляем права администратора ТОЛЬКО в рамках namespace
```
kubectl create rolebinding gitlab-ci-admin \
  --clusterrole=admin \
  --serviceaccount=pelmennaya:gitlab-ci \
  -n pelmennaya
```

# Получение токена
```
bash

kubectl get secret -n pelmennaya \
  $(kubectl get serviceaccount gitlab-ci -n pelmennaya -o jsonpath='{.secrets[0].name}') \
  -o jsonpath='{.data.token}' | base64 -d
```

# Настройка kubeconfig для CI/CD
```
yaml

apiVersion: v1
clusters:
- cluster:
    certificate-authority-data: <CA_DATA>
    server: https://158.160.125.90
  name: yc-pelmennaya-cluster
contexts:
- context:
    cluster: yc-pelmennaya-cluster
    user: gitlab-ci
  name: yc-pelmennaya-cluster
current-context: yc-pelmennaya-cluster
kind: Config
users:
- name: gitlab-ci
  user:
    token: <SERVICE_ACCOUNT_TOKEN>
```

##  Проверка состояния приложения
```
bash

# Проверить все ресурсы
kubectl get all -n pelmennaya

# Проверить ingress
kubectl get ingress -n pelmennaya

# Посмотреть логи бэкенда
kubectl logs -n pelmennaya -l app=backend --tail=10

# Проверить статус подов
kubectl get pods -n pelmennaya -o wide

# Посмотреть события
kubectl get events -n pelmennaya --sort-by='.lastTimestamp'
```

## Управление приложением

Очистка старых подов
```
bash

kubectl delete pod --field-selector=status.phase==Completed -n pelmennaya
```

# Статус инфраструктуры

    Кластер: работает

    Узлы: 2 узла Ready

    Namespace: создан

    Доступ к Kubernetes: настроен

    CI/CD: настроен

    Приложение: развернуто и доступно

### Возможные проблемы и решения

     Поды в статусе Completed

        Это нормально для старых ревизий deployment

        Можно удалить: kubectl delete pod --field-selector=status.phase==Completed -n pelmennaya

    Ошибка доступа к кластеру

        Проверить переменную KUBECONFIG_BASE64 в GitLab CI

        Убедиться, что Service Account имеет нужные права

    Приложение не доступно

        Проверить ingress: kubectl get ingress -n pelmennaya

        Проверить сервисы: kubectl get svc -n pelmennaya

        Проверить логи подов: kubectl logs -n pelmennaya -l app=backend

 ### Релизный цикл и версионирование

## Стратегия версионирования

    Теги образов: gitlab.../backend:${CI_COMMIT_SHORT_SHA}

    Хранение артефактов: GitLab Container Registry

## Процесс релиза

    Разработка: Ветка feature/*

    Тестирование: Автоматические тесты в CI

    Ревью: Code review через Merge Request

    Слияние: В ветку diplom

    Деплой: Автоматический деплой в Kubernetes

    Мониторинг: Проверка работоспособности

##  Мониторинг

Приложение имеет встроенную поддержку метрик Prometheus. Развернуты Prometheus для сбора метрик и Grafana для визуализации.

### Доступные эндпоинты приложения:
- `GET /metrics` - метрики Prometheus (Go + кастомные метрики)
- `GET /health` - health check эндпоинт

### Развертывание мониторинга через CI/CD:
1. Перейдите в GitLab: CI/CD → Pipelines
2. Найдите джобу **"deploy_monitoring"**
3. Нажмите **"Run job"**

### Или вручную через kubectl:
```bash
# Создаем namespace
kubectl create namespace monitoring

# Создаем секрет с паролем Grafana
kubectl create secret generic grafana-secret \
  --from-literal=admin-user=admin \
  --from-literal=admin-password=YourSecurePassword123 \
  -n monitoring

# Развертываем мониторинг
kubectl apply -f monitoring/

Доступ к системам мониторинга:
Внешний доступ:

    Grafana: http://grafana.pelmen.solopenkov.ru

        Логин: admin

        Пароль: сгенерирован автоматически (смотрите в логах CI/CD)

    Prometheus: доступен только внутри кластера

Локальный доступ (через port-forward):
bash

# Grafana (http://localhost:3000)
kubectl port-forward svc/grafana 3000:3000 -n monitoring

# Prometheus (http://localhost:9090)
kubectl port-forward svc/prometheus 9090:9090 -n monitoring

# Метрики бэкенда (http://localhost:8081/metrics)
kubectl port-forward svc/backend-service 8081:8081 -n pelmennaya

Дашборды в Grafana:

После входа в Grafana:

    Нажмите "+" → Import

    Используйте ID: 6417 (Kubernetes Cluster Monitoring)

    Выберите источник данных: Prometheus

    Сохраните как "NK Pelmeni Monitoring"

Собираемые метрики:

    - Стандартные метрики Go (goroutines, memory, GC)

    - HTTP метрики (количество запросов, задержки)

    - Кастомные метрики приложения (requestCount, requestLatency)

    - Доступность сервисов (health checks)

    - Состояние Kubernetes кластера