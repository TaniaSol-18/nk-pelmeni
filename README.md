# nk-pelmeni - Интернет-магазин пельменей

## Описание проекта

Интернет-магазин пельменей с бэкендом на Go и фронтендом на Vue.js.

## Что сделано

### ✅ Инфраструктура
- Создан Kubernetes кластер `pelmennaya-cluster` в Yandex Cloud
- Создана Node Group с 2 узлами (Preemptible)
- Создан namespace `pelmennaya` для изоляции приложения
- Настроен безопасный доступ GitLab CI/CD к кластеру через Kubernetes Service Account
- Добавлен kubeconfig в GitLab CI как переменная `KUBECONFIG_BASE64`

### 🔄 Статус
- **Кластер**: работает
- **Узлы**: 2 узла Ready
- **Namespace**: создан
- **Доступ к Kubernetes**: настроен
- **CI/CD**: настроен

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

### Перед развертыванием приложения, создаю руками namespace в cloud shell
```bash
kubectl create namespace pelmennaya


### Деплой всех компонентов
```bash
kubectl apply -f kubernetes/

## Деплой отдельных компонентов
```bash
kubectl apply -f kubernetes/backend/
kubectl apply -f kubernetes/frontend/
kubectl apply -f kubernetes/ingress.yaml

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

### Управление узлами (через Cloud Shell):
```bash
# Остановка узлов для экономии
yc managed-kubernetes node-group update pelmennaya-nodes --fixed-size 0

# Запуск узлов
yc managed-kubernetes node-group update pelmennaya-nodes --fixed-size 2

# Настройка доступа CI/CD к Kubernetes

## 🔐 Безопасный доступ к кластеру

Для обеспечения безопасного доступа из GitLab CI/CD в Kubernetes кластер используется принцип минимальных привилегий.

### Архитектура доступа


### Настройка Service Account

#### 1. Создание Kubernetes Service Account

```bash
# Создаем service account в целевом namespace
kubectl create serviceaccount gitlab-ci -n pelmennaya

# Предоставляем права администратора ТОЛЬКО в рамках namespace
```bash
kubectl create rolebinding gitlab-ci-admin \
  --clusterrole=admin \
  --serviceaccount=pelmennaya:gitlab-ci \
  -n pelmennaya

  # Получаем токен для аутентификации
```bash
kubectl get secret -n pelmennaya \
  $(kubectl get serviceaccount gitlab-ci -n pelmennaya -o jsonpath='{.secrets[0].name}') \
  -o jsonpath='{.data.token}' | base64 -d

  # Создаем kubeconfig файл для CI/CD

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

    # Добавила переменную в Gitlab CI/CD
      KUBECONFIG_BASE64 - base64-encoded kubeconfig

   

    ### Проверка состояния приложения
```bash
kubectl get all -n pelmennaya
kubectl get ingress -n pelmennaya
kubectl logs -n pelmennaya -l app=backend --tail=10
```

## Docker образы

Приложение упаковано в Docker образы:

### Бэкенд
- **Исходный код:** `backend/`
- **Dockerfile:** `backend/Dockerfile`
- **Регистри:** `$CI_REGISTRY_IMAGE/backend:$CI_COMMIT_SHORT_SHA`

### Фронтенд  
- **Исходный код:** `frontend/`
- **Dockerfile:** `frontend/Dockerfile`
- **Регистри:** `$CI_REGISTRY_IMAGE/frontend:$CI_COMMIT_SHORT_SHA`

### Сборка образов
Образы автоматически собираются и публикуются в GitLab Container Registry

### Версионирование
- Теги образов соответствуют хешу коммита (`$CI_COMMIT_SHORT_SHA`)
- Все образы хранятся в GitLab Container Registry

### Образы бекенда и фронтенда запускаются в ci, а приложение развертывается в кубернетес

### Приложение доступно до адреса: http://pelmen.solopenkov.ru/catalog