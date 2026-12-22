# One-host lab • us-east-1

The template creates billable resources. Review credits, public IPv4, storage and compute pricing first. Use t3.micro only under the older-account exception. Never create a second host for this lab.

1. In the VPC console, find the AWS-managed IPv4 prefix list named `com.amazonaws.us-east-1.ec2-instance-connect` and copy its pl- ID. Select a public subnet with an internet gateway route in your existing VPC. Obtain My IP from the EC2 rule editor without saving a new rule.
2. After authorization, upload lab.yml to CloudFormation in us-east-1, name the stack shopcalc-68, supply those IDs and your own IPv4 address with /32. Keep the default AMI. Review the proposed resources before creation. No SSH key or IAM instance profile is required.
3. Stack creation does not guarantee setup completed. Use EC2 Instance Connect over public IPv4 as ec2-user and run the checks below. If the marker is missing, inspect /var/log/cloud-init-output.log privately. Jenkins may print a setup secret there.

```bash
sudo cloud-init status --wait
sudo test -f /var/lib/shopcalc-ready && echo ready
date -Is
swapon --show
systemctl is-active docker jenkins
sudo -u jenkins docker version
JAVA_HOME=/opt/jdk17 mvn -version
ansible-playbook --version
```

4. Use a trusted encrypted connection for Jenkins credentials. The default native Jenkins listener on 8080 uses HTTP. Configure TLS before sending passwords over the public internet. Retrieve the unlock password privately with `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`. Install suggested plugins including Git, Pipeline and JUnit. Set one executor. Docker group membership gives Jenkins root-equivalent power. Run only reviewed commits from the trusted main branch.
5. Create a Pipeline job, choose Pipeline script from SCM, Git, https://github.com/LaibaBatool3/csc418-final-68.git, branch */main and script Jenkinsfile. Run once to register polling. Approve the deployment and verify both smoke checks. Clone the same repository as ec2-user and follow the Ansible instructions.
6. Record the live security group with a timestamp. Mask IPs and account IDs. Stop the instance whenever idle. Recheck its public address and your /32 after a restart. Keep evidence off the instance. After the viva and separate confirmation, deleting this stack removes the instance, its root volume and the group. Verify all three are gone.

| TCP | Allowed source | Reason |
|---|---|---|
| 22 | EC2 Instance Connect regional IPv4 prefix | Browser SSH only |
| 8068 | My IP /32 | Test the mapped app |
| 8080 | My IP /32 | Review and approve builds |
| 9090 | My IP /32 | Observe alerts and targets |
| 9100 | No inbound rule | Prometheus scrapes locally |

References: [AWS Instance Connect](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-instance-connect-prerequisites.html) and [Jenkins RPM installation](https://www.jenkins.io/doc/book/installing/linux/).
