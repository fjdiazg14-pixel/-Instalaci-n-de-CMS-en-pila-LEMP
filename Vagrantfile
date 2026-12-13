Vagrant.configure("2") do |config|
  config.vm.box = "debian/bookworm64"
  config.vm.define "lemp" do |web|
    web.vm.hostname = "lempFranciscoJavierDiazGarron"
    web.vm.network "forwarded_port", guest: 80, host: 8080
    web.vm.network "forwarded_port", guest: 443, host: 8443
    web.vm.synced_folder ".", "/vagrant", disabled: false
    web.vm.provider "virtualbox" do |vb|
      vb.name = "lempFranciscoJavierDiazGarron"
      vb.memory = "1536"
      vb.cpus = 2
    end
    web.vm.provision "shell", path: "provision/lemp.sh"
    web.vm.provision "shell", path: "provision/wordpress.sh"
    web.vm.provision "shell", path: "provision/https.sh"
    web.vm.provision "shell", path: "provision/security.sh"
  end
end
