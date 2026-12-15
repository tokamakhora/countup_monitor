# SPDX-FileCopyrightText: 2026 Yoshinari Aita
# SPDX-License-Identifier: BSD-3-Clause

from setuptools import find_packages, setup

package_name = 'countup_monitor'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['test']),
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='Yoshinari Aita',
    maintainer_email='tokamakhora0224@gmail.com',
    description='Monitors a count-up topic and warns when messages stop.',
    license='BSD-3-Clause',
    extras_require={
        'test': [
            'pytest',
        ],
    },
    entry_points={
        'console_scripts': [
            'monitor = countup_monitor.monitor:main',
        ],
    },
)
