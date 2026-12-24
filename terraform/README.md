We will use the module to create the VPC, two private subnets which will house EKS worker nodes, two public subnets which will house the NAT Instance in one of them.  The module will create the NAT Instance automatically.  The other public subnet is because the AWS Load Balancer requires at least two public subnets in different AZs.


Run the following tests from each worker node to ensure that the worker nodes are indeed accessing the internet through the NAT device only:

- Test 1:

```
kubectl run quick-test --rm -i --restart=Never --image=curlimages/curl -- curl -s https://example.com
```

- Test 2

```
kubectl get nodes
```

Run `ip-check`
```
kubectl run ip-check --rm -i --tty --restart=Never --image=curlimages/curl \
  --overrides='{"spec": {"nodeName": "<NODE_NAME>"}}' \
  -- curl -s https://ifconfig.me
```

If worker nodes are indeed accessing the internet through NAT, command above should print:
```<NAT_IP_ADDRESS>pod "ip-check" deleted from default namespace```

`ifconfig.me` returns the NAT device's public IP address (NAT_IP_ADDRESS), the text `pod "ip-check" deleted ...` appears immediately after because ifconfig.me doesn't add a trailing newline.

To test for all worker nodes, run the following code in a shell script:

```
for node in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}'); do
  echo -n "$node: "
  kubectl run ip-check --rm -i --restart=Never --image=curlimages/curl \
    --overrides="{\"spec\": {\"nodeName\": \"$node\"}}" \
    -- curl -s https://ifconfig.me 2>/dev/null
  echo ""
done
```