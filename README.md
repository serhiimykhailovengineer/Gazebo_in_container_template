# Gazebo Harmonic + ROS 2 Jazzy на macOS

Один Compose, спільний образ, чотири контейнери.

| Сервіс | Що запускає |
| --- | --- |
| gazebo | Gazebo Sim 8 у режимі сервера, фізику й сенсори TurtleBot 3 у світі tb3_sandbox |
| ros2 | Створення робота, ros_gz_bridge та robot_state_publisher. Робоча тека ./ws змонтована в /ws |
| nav | Nav2 з картою tb3_sandbox та AMCL. Для SLAM задайте SLAM=True у .env |
| rviz | RViz 2 з конфігурацією Nav2 та власним noVNC |

## Запуск

На Mac потрібні Docker Compose, Gazebo Harmonic і двостороння IP-доступність
між Mac та контейнером gazebo. Використайте OrbStack з доступом за IP або
налаштуйте маршрутизацію до мережі контейнерів у Docker Desktop.
Звичайного пробросу порту для Gazebo Transport недостатньо.
Для встановлення Gazebo виконайте `brew tap osrf/simulation` і `brew install gz-harmonic`.

З кореня проєкту виконайте

```sh
./mac/run_gz_mac.sh
```

Скрипт бере адресу Mac з en0. Для іншого інтерфейсу вкажіть MAC_IP у .env.
Скрипт запускає Compose, копіює моделі в .gz-assets і відкриває лише GUI
Gazebo на Mac. Закриття вікна залишає симуляцію активною.

Відкрийте [RViz](http://127.0.0.1:6080/vnc.html?autoconnect=true&resize=scale).
noVNC автоматично підлаштує масштаб робочого столу під розмір вкладки.
Через 2D Pose Estimate задайте початкову позу біля x = −2, y = −0.5,
стрілкою вздовж +X. Після локалізації виберіть Nav2 Goal на вільній ділянці.

## Перевірка й зупинка

Для роботи без GUI Gazebo достатньо першої команди.

```sh
docker compose up -d --build --wait
docker compose ps
docker compose exec ros2 bash -ic 'ros2 topic echo /clock --once'
docker compose exec ros2 bash -ic 'ros2 topic echo /scan --once --field header'
docker compose exec nav bash -ic 'ros2 lifecycle get /bt_navigator'
docker compose logs --tail=80 gazebo ros2 nav rviz
docker compose down
```

Якщо RViz працює, а GUI Gazebo не знаходить сервер, перевірте виведені
скриптом IP, маршрутизацію та дозволи мережевого екрана macOS.
`--wait` перевіряє доступність сервісу створення моделей Gazebo.
Готовність Nav2 перевіряйте окремо за станом active.

Попередні приклади з камерою, GStreamer та окремим Compose для Nav2
збережені в legacy/. Робочу теку перенесено з nav2_stack/ws до ./ws.
