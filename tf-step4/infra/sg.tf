# 목표 : ec2가 3개, sg도 3개 구성되어야 함
# 1. locals : 반복적인 부분 정의
locals {
  security_groups ={
    web = {
        ingress = {
            ssh ={
                port = 22,
                cidr = ["0.0.0.0/0"]
            }
            http = {
                port = 80,
                cidr = ["0.0.0.0/0"]
            }
        }
    }
    was = {
        ingress = {
            ssh ={
                port = 22,
                cidr = ["0.0.0.0/0"]
            }
            # web -> was 진입 -> 방식 변경
            # tcp = {
            #    port =
            #    cidr = 
            #}
        }
    }
    db = {
        ingress = {
            # 관리 : web => db
            ssh ={
                port = 22,
                cidr = ["0.0.0.0/0"]
            }
            # web -> was 진입 -> 방식 변경
            # tcp = {
            #    port =
            #    cidr = 
            #}
  }
}
# 2. sg 구성
resource "aws_security_group" "sg" {
    # 반복 데이터 설정
    for_each = local.security_groups
    # 3개 생성 => 이름이 각각 부여, 누가 만들지, 그룹으로 묶여서 관리되는 형태
    # 접두사(공통이름)-web,hashi,key 값 등등 ex)ai-cp2-06-web-해시값....
    name_prefix = "${var.my_id}-${each.key}-sg-"
    description = "${upper(each.key)} Security Group"
    # vpc 지정
    vpc_id = aws_vpc.ai-cp2-06-vpc.id
    # 동적으로 세팅 => ingress
    dynamic "ingress" {
        for_each = each.value.ingress
        content {
            from_port = ingress.value.port
            to_prot   = ingress.value.port
            protocol  = "tcp" # 고정값
            cidr_block = ingress.value.cidr
        }
    }
    # 아웃 바운드
    egress {
        protocol  = "-1" 
        from_port = 0
        to_prot   = 0
        cidr_block = ["0.0.0.0"]
    }
}
# 3. web -> was Role 선언

# 4. web -> db Role 선언