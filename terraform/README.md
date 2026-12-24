We will use the module to create the VPC, two private subnets which will house EKS worker nodes, two public subnets which will house the NAT Instance in one of them.  The module will create the NAT Instance automatically.  The other public subnet is because the AWS Load Balancer requires at least two public subnets in different AZs.


Run the following from each worker node to ensure that the worker nodes are indeed accessing the internet through the NAT device only:

```
kubectl get nodes
```

```
kubectl run ip-check --rm -i --tty --restart=Never --image=curlimages/curl \
  --overrides='{"spec": {"nodeName": "<NODE_NAME>"}}' \
  -- curl -s https://ifconfig.me
```

If worker nodes are indeed accessing the internet through NAT, command above should print:
```<NAT_IP_ADDRESS>pod "ip-check" deleted from default namespace```

`ifconfig.me` returns the NAT device's public IP address (<NAT_IP_ADDRESS>)—the text just ran together because ifconfig.me doesn't add a trailing newline.