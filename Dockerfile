FROM --platform=linux/amd64 ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Otimizações
ENV WINEDEBUG=-all
ENV LIBGL_ALWAYS_SOFTWARE=1
ENV MESA_GL_VERSION_OVERRIDE=3.3
ENV MALLOC_ARENA_MAX=2
ENV MOZ_USE_XINPUT2=1
ENV GDK_BACKEND=x11
ENV XLIB_SKIP_ARGB_VISUALS=1

RUN apt update && \
    apt install -y --no-install-recommends \
        xfce4 \
        tigervnc-standalone-server \
        novnc \
        websockify \
        firefox \
        dbus-x11 \
        sudo \
        curl \
        wget \
        xterm \
        tzdata \
        ca-certificates \
        openssl \
        xubuntu-icon-theme && \
    apt clean && \
    rm -rf /var/lib/apt/lists/*

RUN touch /root/.Xauthority

EXPOSE 5901
EXPOSE 6080

CMD bash -c '\
mkdir -p ~/.vnc && \
echo "startxfce4" > ~/.vnc/xstartup && \
chmod +x ~/.vnc/xstartup && \
vncserver \
-localhost no \
-SecurityTypes None \
-depth 16 \
-geometry 1024x768 \
-I-KNOW-THIS-IS-INSECURE && \
openssl req -new -subj "/C=JP" -x509 -days 365 -nodes \
-out self.pem -keyout self.pem && \
websockify -D \
--web=/usr/share/novnc/ \
--cert=self.pem \
6080 localhost:5901 && \
tail -f /dev/null'
