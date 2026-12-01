# DevOps_junior — Мониторинг процесса test

Тестовое задание на позицию DevOps junior от компании Effective MobileИсточник условия: https://github.com/9868-08/Effective-Mobile

## Что я сделал и не сделал

Сделано:
1. Bash-скрипт мониторинга процесса test (`monitoring.sh`), параметры можно менять через переменные окружения.
2. Отслеживание перезапуска процесса по смене PID и запись в `/var/log/monitoring.log`.
3. Проверка доступности https://test.com/monitoring/test/api по HTTPS с таймаутом 10 секунд и записью кода ошибки `curl`.
4. Юниты systemd (`monitoring.service` и `monitoring.timer`) для автозапуска и работы раз в минуту.
5. Обработка пустого PID-файла и ситуации, когда запущено несколько процессов `test`.
6. Автопроверка синтаксиса (`bash -n` и `shellcheck`) в GitHub Actions.

Не сделано: ротация логов (`logrotate`), отдельный системный пользователь и блокировка `flock` — слишком долго разбираться с нуля, не укладывается в 6–8 часов.

## Как запустить на своём Linux

1. Склонировать репозиторий и закинуть файлы в нужные папки:
```bash
git clone https://github.com/candyismylife569-sketch/DevOsp_junior_.git
cd DevOsp_junior_
sudo cp monitoring.sh /usr/local/bin/monitoring.sh
sudo chmod +x /usr/local/bin/monitoring.sh
sudo cp monitoring.service monitoring.timer /etc/systemd/system/
```

2. Обновить systemd и включить таймер:
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now monitoring.timer
```

3. Проверить, что таймер запустился:
```bash
systemctl list-timers --all | grep monitoring
```

## Как проверял

1. Создал и запустил фейковый процесс `test` в фоне:
```bash
printf '#!/bin/sh\nsleep 300\n' > /tmp/test
chmod +x /tmp/test
/tmp/test &
```

2. Прогнал скрипт первый раз — создался `/tmp/test_monitor.pid`, а в `/var/log/monitoring.log` записалась ошибка `curl`, так как `test.com` недоступен:
```bash
sudo /usr/local/bin/monitoring.sh
cat /var/log/monitoring.log
```

3. Убил процесс, запустил заново и ещё раз прогнал скрипт — в логе появилась строка о смене PID:
```bash
pkill -x test
/tmp/test &
sudo /usr/local/bin/monitoring.sh
cat /var/log/monitoring.log
```

4. Проверил, что при рабочем адресе ошибки в лог не пишутся:
```bash
sudo MONITORING_URL="[https://example.com](https://example.com)" /usr/local/bin/monitoring.sh
```

5. Посмотрел логи самого сервиса в systemd:
```bash
journalctl -u monitoring.service -n 20 --no-pager
```




