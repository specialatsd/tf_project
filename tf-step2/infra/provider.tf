# 공급자
# 리전 정보만 기재, 변수를 통해서 세팅도 가능
provider "aws" {
    #region = "ap-northeast-2"
    # 리전값을 변수로 지정
    region = var.region
}

