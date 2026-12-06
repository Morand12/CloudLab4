# Подготовка Ubuntu в VirtualBox на ноутбуке

1. Если VirtualBox установлен, используйте его; если нет, возьмите Windows-установщик
   с [официальной страницы Oracle](https://www.virtualbox.org/wiki/Downloads).
   Установка добавляет драйверы и может потребовать прав администратора;
   активный VPN, WSL или настройки гипервизора без необходимости не меняйте.
   [Руководство Oracle по созданию VM](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/create-vm.html).
2. Скачайте именно **Server install image (AMD64)** для
   [Ubuntu 24.04 LTS](https://releases.ubuntu.com/noble/) и `SHA256SUMS`.
   В PowerShell `Get-FileHash -Algorithm SHA256 <путь-к-iso>`, затем сравните
   с записью для того же имени ISO в `SHA256SUMS`.
3. В новой VM выберите Ubuntu 64-bit, 2 vCPU, 2–4 ГБ RAM, динамический VDI 20–30 ГБ,
   NAT. Не подключайте существующие диски Windows. В Ubuntu Installer можно выбрать
   **Skip Unattended Installation** в VirtualBox и пройти обычную установку. Для
   учебной VM задайте отдельный логин и пароль, не используйте пароль Windows.
4. Для переноса проекта годится общая папка VirtualBox (нужны Guest Additions)
   либо `scp` с **локальным** SSH-пробросом. Он нужен только для копирования:
   веб-порты лабораторной не пробрасываем.
   - В Ubuntu установите `openssh-server` и запустите `sudo systemctl enable --now ssh`.
   - В настройках этой VM: Network → Adapter 1 → NAT → Advanced → Port Forwarding.
     На свободный хост-порт (например, 2224) создайте правило TCP
     `127.0.0.1:2224 → гостевой порт 22`; Guest IP можно оставить пустым.
     Не оставляйте Host IP пустым: так SSH мог бы стать доступен из локальной сети.
   - Из PowerShell, открытого в **родительской** папке передаваемого проекта:
     `scp -P 2224 -r .\lab4 ИМЯ_ПОЛЬЗОВАТЕЛЯ_UBUNTU@127.0.0.1:~/`.
     Убедитесь, что отпечаток ключа соответствует VM: в её терминале
     `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Затем вернитесь к
     `cd ~/lab4` в Ubuntu. После передачи временный SSH-проброс можно удалить.
5. Если холодный запуск VM недоступен из-за VT-x/AMD-V, Hyper-V или драйверов,
   сначала зафиксируйте точную ошибку VirtualBox. Не отключайте защиты Windows,
   WSL либо Hyper-V наугад и не заменяйте гостя Docker Desktop: в задании требуется
   Ubuntu Server на VirtualBox.
