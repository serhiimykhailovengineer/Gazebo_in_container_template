
FROM ros:jazzy-ros-base

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
        # ROS 2 desktop (RViz 2, rqt and demos)
        ros-jazzy-desktop \
        # Gazebo Harmonic and the ROS 2 integration
        ros-jazzy-ros-gz \
        # Nav2, its bringup and the minimal TurtleBot 3/4 simulations for Gazebo Harmonic
        ros-jazzy-navigation2 \
        ros-jazzy-nav2-bringup \
        ros-jazzy-nav2-minimal-tb3-sim \
        ros-jazzy-slam-toolbox \
        # Tools
        ros-jazzy-rmw-cyclonedds-cpp \
        ros-jazzy-teleop-twist-keyboard \
        python3-colcon-common-extensions \
        python3-rosdep \
        git nano less iproute2 iputils-ping \
        # Software OpenGL
        mesa-utils libgl1-mesa-dri libglx-mesa0 libegl-mesa0 \
        # Virtual desktop: X server, window manager, VNC and noVNC
        xvfb fluxbox wmctrl x11vnc novnc websockify xterm \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY desktop.sh /usr/local/bin/desktop.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/desktop.sh \
    && echo 'source /usr/local/bin/entrypoint.sh' >> /root/.bashrc

WORKDIR /ws
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
COPY gazebo.sh robot.launch.py /opt/sim/
