# Monitoring on the lab EC2 host

From the repository root on Amazon Linux 2023 x86_64, with Ansible and passwordless sudo, run:

```bash
date -Is
ansible-playbook -i localhost, ansible/site.yml
promtool test rules ansible/test.yml
ansible-playbook -i localhost, ansible/site.yml
date -Is
```

Capture the second recap. Expect changed=0. Check both jobs under Prometheus Status > Target health. AppDown watches scrape success. HighCPU subtracts mean idle seconds per second from one, then multiplies by 100. Each condition must persist for a minute. The test uses synthetic counters and does not load the host.

## E3 drift repair

Start recording with both jobs UP. Keep the clock visible.

```bash
date -Is
sudo systemctl stop node_exporter
```

Wait for the node job to go DOWN (allow one 20s scrape and timeout). Capture it before continuing.

```bash
date -Is
ansible-playbook -i localhost, ansible/site.yml
date -Is
systemctl is-active node_exporter
```

Capture the recap and the node job UP after the next scrape. Only the start task should change, giving changed=1. If other tasks changed, inspect them before repeating from a stable baseline. The exporter listens on loopback only.
