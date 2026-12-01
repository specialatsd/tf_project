# 목표시스템
```
VPC CIDR (10.0.0.0/16), 멀티 AZ (x)

                    Internet
                        │
                Internet Gateway
                        │
                Public Route Table
                        │
      ┌─────────────────┴─────────────────┐
      │                                   │
 Public Subnet (10.0.1.0/24)        Private Subnet (10.0.2.0/24) 
      │                                   │
      │                                   │
 ┌────────────┐                    ┌────────────┐
 │ Web EC2    │                    │ WAS EC2    │
 │ nginx      │     -(SSH)->       │ FastAPI    │
 └────────────┘                    └────────────┘
                                          │
                                    ┌────────────┐
                                    │ DB EC2     │
                                    │ mysql      │
                                    └────────────┘
---------------------------------------------------------
+-----------------------------------------------------------------------------------+
| AWS Cloud (ap-northeast-2 : 서울 리전)                                              |
|                                                                                   |
|  [ VPC: 10.0.0.0/16 ] (가상 네트워크 )                                              |
|                                                                                   |
|   +---------------------------------------+ +----------------------------------+  |
|   | Public Subnet (10.0.1.0/24)           | | Private Subnet (10.0.2.0/24)     |  |
|   | (외부 공개 구역)                        | |  (내부 보안 구역)                  |  |
|   |                                       | |                                  |  |
|   |  [web]                                | |           [ DB, was ]            |  |
|   +---------------------------------------+ +----------------------------------+  |
|                       |                                      |                    |
|                       | (직접 연결)                           | (NAT 통해 출구만 연결)|
|                       v                                      v                    |
|  [ Internet Gateway: igw/요청/응답 ok ]            [ NAT Gateway : 고가/pull만 ]     |
|                      |                                       |                    |
+----------------------+---------------------------------------+--------------------+
                       |                                       |
                       +------------------[ 인터넷  ]------------+
```

# 리소스 구성
```
/AWS
L VPC
    L Internet Gateway
        L public Route Table
            L public subnet
                L EC2 (web) - SG(22,80,443) - EIP
    ----------------------------------------------
    L Nat Gateway
        L private Route Table
            L private subnet
                L EC2 (was) - SG (22, 8000)
                L EC2 (db)  - SG (22, 3306)     or RDS
```             

# 구성상 특징
- 반복
    - locals, for_each, dynamic 활용
- SG
    - 반복
        - SG (22,80,443)
        - SG (22,8000)
        - SG (22,3306)
- EC2
    - 반복
        - 인스턴스 유형 상이 예측, 소속 서브넷, sg가 상이함

# 인프라 구성 파일
```
/
L infra
    L version.tf
    L provider.tf
    L variables.tf
    L vpc.tf        : 네트워크 (vpc, subnet, igw, nat, routetable, routetable alloc..)
    L sg.tf         : 보안그룹 (ec2)
    L ec2.tf        : ec2     (ec2,ami,eip)
    L outputs.tf    : (일단 주석처리하고 진행)
```

# 구동
```
terraform -chdir=./tf-step4/infra init
terraform -chdir=./tf-step4/infra fmt
terraform -chdir=./tf-step4/infra validate
terraform -chdir=./tf-step4/infra plan
```