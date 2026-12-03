# Security Groups & NACL - They confuse

NACL are firewalls made for subnets, while Security Group are firewalls made for Instances

Firewalls are security system that acts as gatekeeper on your network(Inbound and Outbound)

Default NACL allows in and out

My question now becomes what makes NACL stateful and SG stateless?

defense in depth: Cloud architectures split firewall duties into two layers. NACLs act as a fast, coarse outer filter at the subnet border (supporting explicit DENY rules), while Security Groups act as smarter, stateful firewalls right at the individual instance's network interface where connection tracking is manageable.


![alt text](image-1.png)