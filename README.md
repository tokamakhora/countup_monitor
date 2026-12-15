# countup_monitor

ROS 2 のカウントアップトピックを監視し、メッセージが一定時間届かないと警告するパッケージです。センサやロボット実機なしで、トピックの停止を確認できます。

## ノード

### `monitor`

`std_msgs/msg/Int16` 型のカウントを購読します。最後にメッセージを受信してから `timeout_sec` 秒が経つと、警告状態をPublishします。受信が再開したときも復旧状態をPublishします。状態が変化したときだけPublishします。

| 用途 | トピック | 型 |
|---|---|---|
| 購読 | `/countup` | `std_msgs/msg/Int16` |
| Publish | `/countup_timeout` | `std_msgs/msg/Bool` |

`/countup_timeout` の `true` はタイムアウト、`false` は受信再開を表します。

## 動作確認環境

- ROS 2 Jazzy
- Ubuntu 24.04.5 LTS（WSL 2上で動作確認）
- ROS 2以外の追加Pythonライブラリは不要

## ビルド

```bash
$ source /opt/ros/jazzy/setup.bash
$ mkdir -p ~/countup_ws/src
$ cd ~/countup_ws/src
$ git clone https://github.com/tokamakhora/countup_monitor.git
$ cd ~/countup_ws
$ colcon build --packages-select countup_monitor
$ source install/setup.bash
```

## 実行と動作確認

以下はそれぞれ別の端末で実行します。新しい端末を開くたびに、ROS 2とワークスペースの環境設定を読み込んでください。

### 1. 警告トピックを表示する

監視ノードを起動する前に、端末1で警告トピックを表示します。

```bash
$ source /opt/ros/jazzy/setup.bash
$ source ~/countup_ws/install/setup.bash
$ ros2 topic echo /countup_timeout std_msgs/msg/Bool
```

### 2. 監視ノードを起動する

端末2でノードを起動します。既定のタイムアウト時間は2秒です。

```bash
$ source /opt/ros/jazzy/setup.bash
$ source ~/countup_ws/install/setup.bash
$ ros2 run countup_monitor monitor
```

カウントが届かない状態が2秒続くと、端末1に `data: true` が表示されます。

タイムアウト時間は起動時に変更できます。たとえば1秒に設定する場合は、端末2で次のコマンドを使います。

```bash
$ ros2 run countup_monitor monitor --ros-args -p timeout_sec:=1.0
```

### 3. カウントを送る

端末3でカウントを送ります。監視ノードは受信を再開すると復旧状態をPublishし、端末1に `data: false` が表示されます。

```bash
$ source /opt/ros/jazzy/setup.bash
$ source ~/countup_ws/install/setup.bash
$ ros2 topic pub -r 2 /countup std_msgs/msg/Int16 "{data: 1}"
```

端末3で `Ctrl+C` を押して送信を止めると、タイムアウト後に再び `data: true` が表示されます。

## テスト

```bash
$ cd ~/countup_ws
$ bash src/countup_monitor/test/test_monitor.bash ~/countup_ws
$ colcon test --packages-select countup_monitor
$ colcon test-result --verbose
```

GitHub Actionsでも、ROS 2 Jazzy環境でビルドとテストを実行します。

## ライセンス

BSD-3-Clause。詳細は `LICENSE` を参照してください。
