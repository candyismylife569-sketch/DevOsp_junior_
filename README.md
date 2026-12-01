# DevOps_junior - Мониторинг процесса test

Тестовое задание на позицию DevOps junior от компании Effective Mobile.
Ссылка на условие: https://github.com/9868-08/Effective-Mobile

## Что сделал и что не делал

Сделано:
1. Скрипт на bash для мониторинга процесса test (`monitoring.sh`), настройки можно менять через переменные окружения.
2. Проверка перезапуска процесса по смене PID, запись в `/var/log/monitoring.log`.
3. Проверка доступности https://test.com/monitoring/test/api по HTTPS (таймаут 10 сек) и запись кода ошибки `curl` в лог.
4. Юниты systemd (`monitoring.service` и `monitoring.timer`) для автозапуска и запуска раз в минуту.
5. Учел несколько запущенных процессов `test` и пустой PID-файл.
6. Проверка синтаксиса (`bash -n` и `shellcheck`) в GitHub Actions.

Не делал: ротацию логов (`logrotate`), отдельного системного пользователя и блокировку `flock`. С нуля на это уйдет много времени, в 6-8 часов не укладывается.

## Как запустить на Linux

1. Склонировать репозиторий и скопировать файлы:
```bash
git clone [https://github.com/candyismylife569-sketch/DevOsp_junior_.git](https://github.com/candyismylife569-sketch/DevOsp_junior_.git)
cd DevOsp_junior_
sudo cp monitoring.sh /usr/local/bin/monitoring.sh
sudo chmod +x /usr/local/bin/monitoring.sh
sudo cp monitoring.service monitoring.timer /etc/systemd/system/
```

2. Перечитать конфиги systemd и включить таймер:
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now monitoring.timer
```

3. Проверить, что таймер работает:
```bash
systemctl list-timers --all | grep monitoring
```

## Как проверял

1. Сделал тестовый процесс `test` и запустил в фоне:
```bash
printf '#!/bin/sh\nsleep 300\n' > /tmp/test
chmod +x /tmp/test
/tmp/test &
```

2. Запустил скрипт первый раз. Создался `/tmp/test_monitor.pid`, а в `/var/log/monitoring.log` записалась ошибка `curl`, потому что `test.com` не отвечает:
```bash
sudo /usr/local/bin/monitoring.sh
cat /var/log/monitoring.log
```

3. Убил процесс, запустил заново и еще раз вызвал скрипт. В логе появилась запись о перезапуске:
```bash
pkill -x test
/tmp/test &
sudo /usr/local/bin/monitoring.sh
cat /var/log/monitoring.log
```

4. Проверил с рабочим адресом, чтобы убедиться, что без ошибки ничего лишнего в лог не пишется:
```bash
sudo MONITORING_URL="[https://example.com](https://example.com)" /usr/local/bin/monitoring.sh
```

5. Посмотрел логи самого сервиса в systemd:
```bash
journalctl -u monitoring.service -n 20 --no-pager
```
## Пример вывода

После запуска и перезапуска процесса `test` в `/var/log/monitoring.log` появляются такие записи:

```text
2026-12-01 14:18:12 Monitoring server [https://test.com/monitoring/test/api](https://test.com/monitoring/test/api) is unavailable (curl code: 60)
2026-12-01 14:18:18 Process test restarted (old PID: 68960, new PID: 69103)
2026-12-01 14:18:18 Monitoring server [https://test.com/monitoring/test/api](https://test.com/monitoring/test/api) is unavailable (curl code: 60)
```
