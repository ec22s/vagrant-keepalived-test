setup:
	vagrant up nginx1 nginx2

stop:
	vagrant halt nginx1 nginx2

clean:
	vagrant destroy -f nginx1 nginx2

test:
	while true; do curl -s -m 2 192.168.56.3 | grep '<h1>'; sleep 0.5; done

test-failover:
	./failover-test.sh

log-keepalived2:
	vagrant ssh nginx2 -c 'sudo journalctl -u keepalived -f'

log-nginx2:
	vagrant ssh nginx2 -c 'sudo tail -f /var/log/nginx/access.log'
	#
	# stop nginx1 and check if the traffic is moved to nginx2
