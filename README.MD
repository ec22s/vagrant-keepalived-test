# vagrant-keepalived-test

Test simplifying https://github.com/onestraw/vagrant-nginx-keepalived/active-passive

## What does the Vagrantfile do?

* It sets up a 2 VM mini private (host-only) network inside Virtualbox, running AlmaLinux 8.  The two hosts are nginx1 (192.168.56.9) and nginx2 (192.168.56.10).
* It sets a vip address (192.168.56.3), managed by keepalived.  nginx1 is the master (priority 101) and holds the VIP; nginx2 is the backup (priority 100) and only takes over the VIP when nginx1 fails.
* Each host runs one nginx with two roles: a web server on port 8080 with an index page that identifies the host, and a proxy on port 80 that forwards to the web servers.  nginx1's web server is the primary upstream and nginx2's is marked `backup`, so nginx2 only receives traffic when nginx1 is down.

## Getting started

1.  Run ``` make setup ``` (or ``` vagrant up nginx1 nginx2 ```)
2.  Open [http://192.168.56.3/](http://192.168.56.3/) in your host's browser.  This is the virtual IP; it is answered by nginx1 while nginx1 is up.
3.  Open [http://192.168.56.9/](http://192.168.56.9/) and [http://192.168.56.10/](http://192.168.56.10/) to reach each host's proxy directly.  Both forward to nginx1 while it is up.
4.  Open [http://192.168.56.9:8080/](http://192.168.56.9:8080/) and [http://192.168.56.10:8080/](http://192.168.56.10:8080/) to see each host's own web page.
5.  Run ``` make test ``` to watch the responses, then stop nginx on the host holding the VIP (``` vagrant ssh nginx1 -c 'sudo systemctl stop nginx' ```) and the VIP moves to nginx2, which now answers.  Start nginx again and the VIP returns to nginx1.
6.  Run ``` make test-failover ``` to run the fail-over test automatically.  It stops nginx on nginx1, checks that nginx2 answers on the VIP, starts nginx again, and checks that nginx1 answers again.
7.  Run ``` make log-keepalived2 ``` / ``` make log-nginx2 ``` to follow the logs on nginx2.
8.  To shut down the VM's, run ``` make stop ```
9.  To remove the VM's from your hard drive, run ``` make clean ```
10.  If you wish to remove the cached image file from which these machines were created, run ``` vagrant box remove almalinux/8 ```
