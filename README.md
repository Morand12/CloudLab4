# Облачные вычисления. Лабораторная № 4
## Виртуализация и контейнеры

Идентификатор по заданию (фамилия и номер группы): `morozov-7`.

Два независимых сервиса Nginx отвечают на портах 1234 и 4321 в Ubuntu Server.
Контейнеры соединены общей пользовательской bridge-сетью `vnc-net`.
Сначала их запускаем вручную, затем заменяем контейнерами Docker Compose.
[Условие преподавателя](https://github.com/k-shpak-bsu/VNCPublic).

## 1. Виртуальная машина

На ноутбуке в Oracle VirtualBox создайте отдельную VM «Облака-4» (Ubuntu 64-bit):
2 vCPU, 2 ГБ ОЗУ, динамический VDI не меньше 20 ГБ, сеть NAT.
Если есть запас ресурсов, можно выделить 4 ГБ ОЗУ и VDI на 25–30 ГБ.
Установите гостевую систему с [официального ISO Ubuntu Server 24.04 LTS AMD64](https://releases.ubuntu.com/noble/);
сверьте SHA-256 ISO с `SHA256SUMS` с той же страницы перед установкой.
Проверяйте **из терминала гостя**, а не в PowerShell. Настройка VNC, Dockerfile
и проброс HTTP-портов от VirtualBox к Windows для этой работы не нужны.

Скопируйте папку целиком в домашнюю папку Ubuntu, например в `~/lab4`. Инструкция
для чистой машины и варианты передачи файлов: [VirtualBox.md](VirtualBox.md).
Внутри Ubuntu установите Docker Engine и Compose v2 из пакетов Ubuntu:

```bash
getent hosts archive.ubuntu.com
sudo apt update
sudo apt install -y docker.io docker-compose-v2 curl
sudo systemctl enable --now docker
sudo docker version
sudo docker compose version
sudo docker run --rm hello-world
cd ~/lab4
```

Если ваш пакетный источник не видит `docker-compose-v2`, проверьте, что включён
репозиторий `universe`, либо используйте
[официальную инструкцию Docker Engine для Ubuntu](https://docs.docker.com/engine/install/ubuntu/).
Два способа установки не следует смешивать.

## 2. Ручной запуск

Файлы `a/index.html` и `b/index.html` уже содержат `morozov-7`. Чтобы сменить
идентификатор, можно отредактировать их или выполнить `bash prepare-pages.sh lastname-7`.
Выбранные порты гостя: **1234 для A**, **4321 для B**. Внутри nginx слушает 80.

```bash
sudo docker network create vnc-net
sudo docker run -d --name vnc-a --network vnc-net \
  -p 127.0.0.1:1234:80 -v "$PWD/a:/usr/share/nginx/html:ro" nginx:alpine
sudo docker run -d --name vnc-b --network vnc-net \
  -p 127.0.0.1:4321:80 -v "$PWD/b:/usr/share/nginx/html:ro" nginx:alpine

sudo docker ps
curl -fsS http://localhost:1234
curl -fsS http://localhost:4321
sudo docker exec vnc-a wget -qO- http://vnc-b
```

Если `vnc-net` уже есть после вашего прогона, не создавайте её повторно.
До запуска проверьте вывод `sudo docker ps -a`: если имена `vnc-a` или `vnc-b`
уже заняты чужими контейнерами, выберите чистую отдельную VM, не удаляйте их.

**Ожидаемый результат:** A возвращает `Service A: morozov-7`, B возвращает
`Service B: morozov-7`. Запрос из A к B получает строку B по имени `vnc-b`.
В таком обращении запрос идёт на порт 80 внутри Docker-сети, а не на порт 4321 гостя.

Проверка независимости:

```bash
sudo docker stop vnc-b
curl -fsS http://localhost:1234
curl -fsS --max-time 3 http://localhost:4321  # Ожидается ошибка соединения.
sudo docker start vnc-b
curl -fsS http://localhost:4321
```

Чтобы запустить все проверки одним проходом: `bash verify.sh manual`.
Файлы монтируются каталогами; чтобы показать bind mount, измените строку в
`a/index.html` и повторите `curl` без пересоздания контейнера. Восстановите
исходное содержимое командой `bash prepare-pages.sh morozov-7`.

## 3. Docker Compose

Удалите только два контейнера, **которые вы создали вручную**. Внешнюю сеть
и каталоги с HTML сохраняем, Compose использует их повторно.

```bash
sudo docker stop vnc-a vnc-b
sudo docker rm vnc-a vnc-b
sudo docker network inspect vnc-net --format '{{.Name}}'
sudo docker compose config
sudo docker compose up -d
sudo docker compose ps
curl -fsS http://localhost:1234
curl -fsS http://localhost:4321
sudo docker exec vnc-a wget -qO- http://vnc-b
```

```bash
sudo docker compose stop b
curl -fsS http://localhost:1234
curl -fsS --max-time 3 http://localhost:4321  # Ожидается ошибка соединения.
sudo docker compose start b
curl -fsS http://localhost:4321
```

Полная проверка: `bash verify.sh compose`. Если поменяли ID, передайте свой ID
вторым аргументом `verify.sh`. Успешный прогон заканчивается `PASS: compose`.
`sudo docker compose down` остановит учебную систему, сохранив внешнюю сеть и файлы.

## Порядок показа

1. Окно VirtualBox и терминал Ubuntu: `cat /etc/os-release`, версия Docker и Compose.
2. Ручной запуск и проверка (можно сохранить терминальный вывод своей демонстрации).
3. Запуск через Compose: линия `sudo docker compose ps`, обе страницы, `wget` из A в B.
4. Остановка B: порт A отвечает, порт B недоступен. Повторный запуск B возвращает оба ответа.

В условии сдачи требуется **демонстрация работающей VM**, а не публикация исходников на GitHub.
В зачёт идёт реальный вывод команд из гостя, а не ожидаемый вывод из README.
