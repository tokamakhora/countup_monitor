# SPDX-FileCopyrightText: 2026 Yoshinari Aita
# SPDX-License-Identifier: BSD-3-Clause

import time

import rclpy
from rclpy.node import Node
from std_msgs.msg import Bool, Int16


class CountupMonitor(Node):
    def __init__(self):
        super().__init__('countup_monitor')

        self.declare_parameter('timeout_sec', 2.0)
        self.timeout_sec = float(self.get_parameter('timeout_sec').value)
        if self.timeout_sec <= 0:
            raise ValueError('timeout_sec must be greater than zero')
        self.last_message_time = time.monotonic()
        self.timed_out = False

        self.publisher = self.create_publisher(
            Bool, 'countup_timeout', 10
        )
        self.subscription = self.create_subscription(
            Int16, 'countup', self.on_count, 10
        )
        self.timer = self.create_timer(0.1, self.check_timeout)

    def on_count(self, msg):
        self.last_message_time = time.monotonic()

        if self.timed_out:
            self.timed_out = False
            self.publish_state(False)
            self.get_logger().info('Count messages resumed')

    def check_timeout(self):
        elapsed = time.monotonic() - self.last_message_time

        if elapsed >= self.timeout_sec and not self.timed_out:
            self.timed_out = True
            self.publish_state(True)
            self.get_logger().warning('Count messages timed out')

    def publish_state(self, warning):
        msg = Bool()
        msg.data = warning
        self.publisher.publish(msg)


def main(args=None):
    rclpy.init(args=args)
    node = CountupMonitor()

    try:
        rclpy.spin(node)
    finally:
        node.destroy_node()
        rclpy.shutdown()
