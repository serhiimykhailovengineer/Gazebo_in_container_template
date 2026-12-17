from pathlib import Path

from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch_ros.actions import Node


def generate_launch_description():
    tb3 = Path(get_package_share_directory('nav2_minimal_tb3_sim'))
    return LaunchDescription([
        Node(
            package='robot_state_publisher',
            executable='robot_state_publisher',
            parameters=[{
                'use_sim_time': True,
                'robot_description': (tb3 / 'urdf/turtlebot3_waffle.urdf').read_text(),
            }],
        ),
        IncludeLaunchDescription(
            PythonLaunchDescriptionSource(str(tb3 / 'launch/spawn_tb3.launch.py')),
            launch_arguments={'x_pose': '-2.0', 'y_pose': '-0.5', 'z_pose': '0.01',
                              'roll': '0', 'pitch': '0', 'yaw': '0'}.items(),
        ),
    ])
