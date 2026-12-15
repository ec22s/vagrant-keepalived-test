# -*- mode: ruby -*-
# vi: set ft=ruby :

VAGRANTFILE_API_VERSION = "2"

Vagrant.configure(VAGRANTFILE_API_VERSION) do |config|
  config.vm.box = "almalinux/8"
  config.vm.provider "virtualbox" do |v|
    v.customize ["modifyvm", :id, "--memory", 1024]
  end

  config.vm.define :nginx1, primary: true do |nginx1_config|

    nginx1_config.vm.hostname = 'nginx1'
    nginx1_config.vm.network :private_network, ip: "192.168.56.9"
    nginx1_config.vm.provision :shell, :path => "nginx-setup.sh", :args => ["MASTER", "101"]

  end
  config.vm.define :nginx2 do |nginx2_config|

    nginx2_config.vm.hostname = 'nginx2'
    nginx2_config.vm.network :private_network, ip: "192.168.56.10"
    nginx2_config.vm.provision :shell, :path => "nginx-setup.sh", :args => ["BACKUP", "100"]

  end
end
