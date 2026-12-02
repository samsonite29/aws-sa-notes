# NAT Gateway

A NAT gateway is a Network Address Translation (NAT) service. You can use a NAT gateway so that instances in a private subnet can connect to services outside your VPC but external services can't initiate a connection with those instances. Outboud traffic only...

standard NAT gateways (referred to as zonal NAT gateways), which operate in a single Availability Zone, regional NAT gateways operates across multi azs

 There are two types of nat gateway connectivity:

 Public - You create a public NAT gateway in a public subnet and must associate an Elastic IP address with the NAT gateway at creation. private subnet -> NAT GW -> IGW, outbound traffic would flow from the private subnet, NAT GW and then through IGW that connects us to the internet.
 Private - Coming soon


 ![alt text](NATGW.png)

## References

1. [https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-basics.html]
