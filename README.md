# nk-pelmeni - Интернет-магазин пельменей

## Описание проекта

Интернет-магазин пельменей с бэкендом на Go и фронтендом на Vue.js.

## Что сделано

### ✅ Инфраструктура
- Создан Kubernetes кластер `pelmennaya-cluster` в Yandex Cloud
- Создана Node Group с 2 узлами (Preemptible)
- Получен kubeconfig через Cloud Shell
- Добавлен kubeconfig в GitLab CI как переменная `KUBECONFIG_BASE64`

### 🔄 Статус
- **Кластер**: работает
- **Узлы**: 2 узла Ready
- **Доступ к Kubernetes**: настроен
- **CI/CD**: в процессе настройки

## Запуск приложения локально

### Бэкенд
```bash
cd backend
go run ./cmd/api


### Фронтенд
```bash
cd frontend
npm install
npm run serve


## Структура Kubernetes манифестов

kubernetes/
├── namespace.yaml # Пространство имен
├── backend/
│ ├── deployment.yaml # Deployment бэкенда
│ └── service.yaml # Service бэкенда
├── frontend/
│ ├── deployment.yaml # Deployment фронтенда
│ └── service.yaml # Service фронтенда
└── ingress.yaml # Ingress для доступа извне


### Деплой всех компонентов
```bash
kubectl apply -f kubernetes/

## Деплой отдельных компонентов
bash

kubectl apply -f kubernetes/backend/
kubectl apply -f kubernetes/frontend/

## CI/CD Pipeline

### Этапы пайплайна:
1. **build** - сборка бэкенда и фронтенда
2. **test** - запуск тестов Go
3. **deploy** - деплой в Kubernetes кластер

### Ручные операции:
- **stop_app** - остановка приложения (replicas=0)
- **start_app** - запуск приложения (replicas=2)

### Особенности:
- Запускается в любой ветке
- Использует раздельные манифесты для бэкенда и фронтенда
- Автоматически настраивает доступ к кластеру