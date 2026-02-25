# Oracle Cloud 배포 가이드

이 문서는 PyLadies Seoul 웹사이트를 Oracle Cloud Infrastructure (OCI)에 자동 배포하는 방법을 설명합니다.

## 개요

- **인프라**: Terraform으로 OCI 리소스 관리
- **CI/CD**: GitHub Actions로 자동 배포
- **컨테이너**: Docker로 애플리케이션 패키징
- **배포 방식**: main 브랜치에 푸시할 때마다 자동 배포

## 사전 준비사항

### 1. Oracle Cloud 계정 설정

1. [Oracle Cloud](https://cloud.oracle.com) 계정 생성
2. 무료 티어 활성화 (Always Free 리소스 사용)
3. Compartment 생성 (선택사항)

### 2. OCI API 키 생성

```bash
# API 키 쌍 생성
openssl genrsa -out ~/.oci/oci_api_key.pem 2048
openssl rsa -pubout -in ~/.oci/oci_api_key.pem -out ~/.oci/oci_api_key_public.pem

# 공개 키를 OCI 콘솔에 업로드
cat ~/.oci/oci_api_key_public.pem
```

OCI 콘솔 → Identity & Security → Users → 사용자 선택 → API Keys → Add API Key

### 3. SSH 키 쌍 생성

```bash
# SSH 키 쌍 생성
ssh-keygen -t rsa -b 4096 -f ~/.ssh/oci_key -N ""

# 공개 키 확인
cat ~/.ssh/oci_key.pub
```

## GitHub Secrets 설정

GitHub 저장소 → Settings → Secrets and variables → Actions에서 다음 시크릿들을 추가하세요:

### OCI 관련 시크릿

| 시크릿 이름 | 설명 | 예시 |
|------------|------|------|
| `OCI_TENANCY_OCID` | Tenancy OCID | `ocid1.tenancy.oc1..aaaaa...` |
| `OCI_USER_OCID` | User OCID | `ocid1.user.oc1..aaaaa...` |
| `OCI_FINGERPRINT` | API Key Fingerprint | `aa:bb:cc:dd:ee:ff...` |
| `OCI_REGION` | OCI 리전 | `ap-seoul-1` |
| `OCI_COMPARTMENT_ID` | Compartment OCID | `ocid1.compartment.oc1..aaaaa...` |
| `OCI_PRIVATE_KEY` | API Private Key | `-----BEGIN PRIVATE KEY-----...` |

### SSH 관련 시크릿

| 시크릿 이름 | 설명 |
|------------|------|
| `SSH_PUBLIC_KEY` | SSH 공개 키 내용 |
| `SSH_PRIVATE_KEY` | SSH 개인 키 내용 |

### 애플리케이션 관련 시크릿

| 시크릿 이름 | 설명 | 예시 |
|------------|------|------|
| `DJANGO_SECRET_KEY` | Django SECRET_KEY | `your-secret-key-here` |
| `APP_DOMAIN` | 애플리케이션 도메인 (선택사항) | `pyladies-seoul.com` |

## 배포 프로세스

### 자동 배포 (권장)

1. `main` 브랜치에 코드 푸시
2. GitHub Actions가 자동으로 실행:
   - ✅ 테스트 실행
   - 🏗️ Docker 이미지 빌드 및 푸시
   - 🚀 Oracle Cloud에 인프라 배포
   - 📦 애플리케이션 배포
   - 🔍 헬스 체크

### 수동 배포

```bash
# 로컬에서 수동 배포 (환경 변수 설정 후)
export OCI_TENANCY_OCID="ocid1.tenancy.oc1..aaaaa..."
export OCI_USER_OCID="ocid1.user.oc1..aaaaa..."
export OCI_FINGERPRINT="aa:bb:cc:dd:ee:ff..."
export OCI_REGION="ap-seoul-1"
export OCI_COMPARTMENT_ID="ocid1.compartment.oc1..aaaaa..."
export OCI_PRIVATE_KEY="$(cat ~/.oci/oci_api_key.pem)"
export SSH_PUBLIC_KEY="$(cat ~/.ssh/oci_key.pub)"
export SSH_PRIVATE_KEY="$(cat ~/.ssh/oci_key)"
export DJANGO_SECRET_KEY="your-secret-key-here"

# 배포 스크립트 실행
./scripts/deploy-to-oracle.sh
```

## 인프라 구성

### 생성되는 OCI 리소스

- **Virtual Cloud Network (VCN)**: `10.0.0.0/16`
- **Public Subnet**: `10.0.1.0/24`
- **Internet Gateway**: 인터넷 연결
- **Compute Instance**: `VM.Standard.E2.1.Micro` (Always Free)
- **Security List**: 포트 22, 80, 443 오픈
- **Load Balancer**: (선택사항, 프로덕션용)

### 네트워크 보안

- SSH (포트 22): 모든 IP에서 접근 가능
- HTTP (포트 80): 모든 IP에서 접근 가능  
- HTTPS (포트 443): 모든 IP에서 접근 가능
- 모든 아웃바운드 트래픽 허용

## 애플리케이션 구성

### Docker 컨테이너

- **이미지**: `ghcr.io/your-org/pyladies-seoul:latest`
- **포트**: 8000 (내부) → 80 (외부)
- **볼륨**: media, static 파일용
- **환경변수**: Django 설정

### 자동 배포 기능

- **Cloud-init**: 인스턴스 초기 설정
- **Docker Compose**: 컨테이너 오케스트레이션
- **헬스 체크**: 배포 후 애플리케이션 상태 확인
- **롤백**: 실패 시 이전 버전으로 복구

## 모니터링 및 관리

### 로그 확인

```bash
# 인스턴스에 SSH 접속
ssh -i ~/.ssh/oci_key ubuntu@<INSTANCE_IP>

# 애플리케이션 로그 확인
cd /opt/pyladies-seoul
docker-compose logs -f

# 시스템 상태 확인
sudo systemctl status docker
```

### 애플리케이션 관리

```bash
# 컨테이너 재시작
sudo docker-compose restart

# 최신 이미지로 업데이트
sudo docker-compose pull
sudo docker-compose up -d

# 데이터베이스 마이그레이션
sudo docker-compose exec web python manage.py migrate
```

## 비용 최적화

### Always Free 리소스 활용

- **Compute**: VM.Standard.E2.1.Micro (2개까지 무료)
- **Block Storage**: 200GB까지 무료
- **Load Balancer**: 10Mbps까지 무료
- **Outbound Transfer**: 매월 10TB까지 무료

### 비용 모니터링

- OCI Console → Billing & Cost Management
- Budget Alerts 설정 권장
- 사용하지 않는 리소스 정기 검토

## 문제 해결

### 일반적인 문제

1. **Terraform 실행 실패**
   - API 키 설정 확인
   - 권한 및 정책 확인
   - 리전별 서비스 가용성 확인

2. **인스턴스 접속 불가**
   - SSH 키 쌍 확인
   - Security List 규칙 확인
   - 인스턴스 상태 확인

3. **애플리케이션 접속 불가**
   - Docker 컨테이너 상태 확인
   - 포트 포워딩 설정 확인
   - 방화벽 설정 확인

### 디버깅 명령어

```bash
# 인프라 상태 확인
cd terraform
terraform show

# 인스턴스 상태 확인
oci compute instance list --compartment-id <COMPARTMENT_ID>

# Docker 상태 확인
ssh ubuntu@<INSTANCE_IP> "docker ps -a"

# 로그 확인
ssh ubuntu@<INSTANCE_IP> "journalctl -u docker"
```

## 보안 고려사항

### 네트워크 보안

- SSH 접근은 신뢰할 수 있는 IP만 허용 권장
- HTTPS 인증서 설정 (Let's Encrypt 등)
- WAF (Web Application Firewall) 고려

### 애플리케이션 보안

- Django SECRET_KEY 안전하게 관리
- 환경변수로 민감한 정보 관리
- 정기적인 보안 업데이트

### 백업 및 복구

- 정기적인 데이터베이스 백업
- 인프라 상태 파일 백업
- 재해 복구 계획 수립

## 고급 설정

### 도메인 연결

1. 도메인 구매 및 DNS 설정
2. OCI DNS 서비스 또는 외부 DNS 사용
3. SSL/TLS 인증서 설정

### 로드 밸런서 활성화

```hcl
# terraform/main.tf에서 설정
variable "enable_load_balancer" {
  default = true
}
```

### 모니터링 설정

- OCI Monitoring 서비스 활용
- 애플리케이션 성능 모니터링
- 알림 및 경고 설정

## 참고 자료

- [Oracle Cloud Infrastructure 문서](https://docs.oracle.com/en-us/iaas/)
- [Terraform OCI Provider](https://registry.terraform.io/providers/oracle/oci/latest/docs)
- [GitHub Actions 문서](https://docs.github.com/en/actions)
- [Django 배포 가이드](https://docs.djangoproject.com/en/stable/howto/deployment/)