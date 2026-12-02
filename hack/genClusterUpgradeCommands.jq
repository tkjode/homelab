def ssh(ip; cmd): "ssh -q -o \"UserKnownHostsFile=/dev/null\" -o \"StrictHostKeyChecking=no\" -J gateway " + ip + " " + cmd;

.items 
| map(
    { 
        "hostname": .status.addresses|map(select(.type=="Hostname")) | .[0].address, 
        "ip": .status.addresses|map(select(.type=="InternalIP")) | .[0].address 
    }) 
| map(
        "echo 10 seconds to maintenance on " + .hostname, 
        "sleep 10", 
        "ssh bastion kubectl cordon " + .hostname, 
        "ssh bastion kubectl drain --delete-emptydir-data --ignore-daemonsets " + .hostname,
        "echo Running updates on node " + .hostname, 
        ssh(.ip; "sudo apt update"),
        ssh(.ip; "sudo apt -y dist-upgrade"),
        ssh(.ip; "sudo reboot now"), 
        "sleep 30", 
        "until " + ssh(.ip; "uptime") + "; do printf \".\"; sleep 5; done", 
        "ssh bastion kubectl uncordon " + .hostname
        ) 
| .[]


## Control Plane Master (single)
# sudo apt-mark unhold kubeadm && \
# sudo apt-get update && sudo apt-get install -y kubeadm='1.37.x-*' && \
# sudo apt-mark hold kubeadm
# sudo kubeadm upgrade plan
# sudo kubeadm upgrade apply v1.37.x

## On Nodes
# sudo kubeadm upgrade node


## Update Remainder of Software
# sudo apt-mark unhold kubelet kubectl && \
# sudo apt-get update && sudo apt-get install -y kubelet='1.37.x-*' kubectl='1.37.x-*' && \
# sudo apt-mark hold kubelet kubectl
# sudo systemctl daemon-reload
# sudo systemctl restart kubelet
# sudo kubeadm upgrade node

## General Process
# Query control-plane nodes -> $cpl
# Query NOT control-plane nodes -> $worker
# Pick first control-plane node ($cpl[0])
#   - run kubeadm/kubectl/kubelet unmark, update packages, mark hold  (repeatable function, fn_aptUpgrade)
#   - run the kubeadm upgrade plan & apply $targetVersion   (unique step for control-plane node 0)
#   - run the daemon reload & kubelet restart (repeatable function, fn_restartKube)
# ForEach Remaining Control-Plane Node ($cpl[1:])
#   - fn_pkgUpdate
#   - run the kubeadm upgrade node $targetVersion  (common step for all nodes, fn_updateKube)
#   - fn_restartKube
# ForEach Worker Node ($worker)
#   - fn_aptUpgrade
#   - fn_updateKube
#   - fn_restartKube