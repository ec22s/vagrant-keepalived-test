#!/bin/bash
# Usage: nginx-setup.sh <keepalived state> <keepalived priority>   (MASTER 101 / BACKUP 100)
set -e
STATE=${1:-BACKUP}
PRIORITY=${2:-100}

dnf -y install nginx keepalived

# Lab environment: no firewall, allow nginx to proxy to the backends under SELinux
systemctl disable --now firewalld || true
setsebool -P httpd_can_network_connect 1 || true

# Backend page, identifies which host answered
HOST=$(hostname)
cat > /usr/share/nginx/html/index.html <<EOD
<html><head><title>${HOST}</title></head><body><h1>${HOST}</h1>
<p>This is the default web page for ${HOST}.</p>
</body></html>
EOD

# Configure nginx: :80 load balancer (virtual IP), :8080 local web server (backend)
cat > /etc/nginx/nginx.conf <<'EOD'
worker_processes  1;
pid /run/nginx.pid;

events {
    worker_connections  128;
}

http {
    upstream backend_pool {
        server 192.168.56.9:8080;
        server 192.168.56.10:8080 backup;
    }

    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;

    # load balancer
    server {
        listen 80;
        # virtual address
        server_name 192.168.56.3;

        location / {
            proxy_pass http://backend_pool;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        }
    }

    # web server
    server {
        listen 8080;
        root /usr/share/nginx/html;
    }
}
EOD

cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.orig
systemctl enable nginx
systemctl restart nginx

# Configure ip_nonlocal_bind
echo "net.ipv4.ip_nonlocal_bind=1" > /etc/sysctl.d/99-keepalived.conf
sysctl --system

# Private interface = the non-loopback interface that is not the default-route (NAT) one
NAT_IF=$(ip -o -4 route show to default | awk '{print $5}' | head -1)
IFACE=$(ip -o link show | awk -F': ' '{print $2}' | grep -v -e '^lo$' -e "^${NAT_IF}$" | head -1)

# Configure keepalived
cat > /etc/keepalived/keepalived.conf <<EOD
vrrp_script check_nginx {
        script "/usr/sbin/pidof nginx"
        interval 2                      # check every 2 seconds
        weight 2                        # add 2 points of prio if OK
}

vrrp_instance VI_1 {
        interface ${IFACE}
        state ${STATE}
        virtual_router_id 56
        priority ${PRIORITY}
        virtual_ipaddress {
            192.168.56.3
        }
        track_script {
            check_nginx
        }
}
EOD

systemctl enable keepalived
systemctl restart keepalived
