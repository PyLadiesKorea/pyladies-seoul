#!/bin/bash

# PyLadies Seoul Oracle Cloud 배포 스크립트
set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 로그 함수
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 환경 변수 확인
check_environment() {
    log_info "환경 변수 확인 중..."
    
    required_vars=(
        "OCI_TENANCY_OCID"
        "OCI_USER_OCID" 
        "OCI_FINGERPRINT"
        "OCI_REGION"
        "OCI_COMPARTMENT_ID"
        "SSH_PUBLIC_KEY"
        "SSH_PRIVATE_KEY"
        "DJANGO_SECRET_KEY"
    )
    
    for var in "${required_vars[@]}"; do
        if [[ -z "${!var}" ]]; then
            log_error "환경 변수 $var이 설정되지 않았습니다."
            exit 1
        fi
    done
    
    log_success "모든 필수 환경 변수가 설정되었습니다."
}

# Terraform 초기화 및 배포
deploy_infrastructure() {
    log_info "Oracle Cloud 인프라 배포 중..."
    
    cd terraform
    
    # Private key 파일 생성
    echo "$OCI_PRIVATE_KEY" > /tmp/oci_private_key.pem
    chmod 600 /tmp/oci_private_key.pem
    
    # Terraform 초기화
    terraform init
    
    # 환경 변수 설정
    export TF_VAR_tenancy_ocid="$OCI_TENANCY_OCID"
    export TF_VAR_user_ocid="$OCI_USER_OCID"
    export TF_VAR_fingerprint="$OCI_FINGERPRINT"
    export TF_VAR_region="$OCI_REGION"
    export TF_VAR_compartment_id="$OCI_COMPARTMENT_ID"
    export TF_VAR_ssh_public_key="$SSH_PUBLIC_KEY"
    export TF_VAR_app_domain="${APP_DOMAIN:-pyladies-seoul.com}"
    
    # Terraform 계획 확인
    terraform plan
    
    # 배포 실행
    terraform apply -auto-approve
    
    # 인스턴스 IP 주소 얻기
    INSTANCE_IP=$(terraform output -raw instance_public_ip)
    echo "INSTANCE_IP=$INSTANCE_IP" >> $GITHUB_ENV
    
    cd ..
    log_success "인프라 배포가 완료되었습니다. 인스턴스 IP: $INSTANCE_IP"
}

# 애플리케이션 배포
deploy_application() {
    log_info "애플리케이션 배포 중..."
    
    # SSH private key 파일 생성
    echo "$SSH_PRIVATE_KEY" > /tmp/ssh_private_key
    chmod 600 /tmp/ssh_private_key
    
    # 인스턴스가 준비될 때까지 대기
    log_info "인스턴스가 준비될 때까지 대기 중..."
    for i in {1..30}; do
        if ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ConnectTimeout=5 \
               -i /tmp/ssh_private_key ubuntu@$INSTANCE_IP "echo 'Instance is ready'" &>/dev/null; then
            log_success "인스턴스가 준비되었습니다."
            break
        fi
        log_warning "시도 $i/30 실패, 10초 후 재시도..."
        sleep 10
    done
    
    # 애플리케이션 설정 및 배포
    ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
        -i /tmp/ssh_private_key ubuntu@$INSTANCE_IP "
        set -e
        cd /opt/pyladies-seoul
        
        # 환경 변수 업데이트
        cat > .env << EOF
SECRET_KEY=$DJANGO_SECRET_KEY
DEBUG=False
ALLOWED_HOSTS=${APP_DOMAIN:-*},localhost,127.0.0.1,$INSTANCE_IP
CSRF_TRUSTED_ORIGINS=https://${APP_DOMAIN:-localhost},http://localhost,http://127.0.0.1,http://$INSTANCE_IP
DOCKER_ENV=true
EOF
        
        # Docker 로그인 (GitHub Container Registry)
        echo '$GITHUB_TOKEN' | docker login ghcr.io -u $GITHUB_ACTOR --password-stdin
        
        # 최신 이미지 pull 및 배포
        docker-compose pull || true
        docker-compose down || true
        docker-compose up -d
        
        # 헬스 체크
        echo 'Waiting for application to start...'
        sleep 30
        
        # 간단한 헬스 체크
        if curl -f http://localhost/ &>/dev/null; then
            echo '✅ Application is running successfully!'
        else
            echo '❌ Application health check failed'
            docker-compose logs
            exit 1
        fi
    "
    
    log_success "애플리케이션 배포가 완료되었습니다."
}

# 배포 후 검증
verify_deployment() {
    log_info "배포 검증 중..."
    
    # 외부에서 애플리케이션 접근 확인
    for i in {1..10}; do
        if curl -f "http://$INSTANCE_IP/" &>/dev/null; then
            log_success "✅ 애플리케이션이 정상적으로 작동 중입니다!"
            log_info "🌐 애플리케이션 URL: http://$INSTANCE_IP/"
            return 0
        fi
        log_warning "시도 $i/10 실패, 10초 후 재시도..."
        sleep 10
    done
    
    log_error "❌ 애플리케이션 헬스 체크에 실패했습니다."
    return 1
}

# 정리
cleanup() {
    log_info "임시 파일 정리 중..."
    rm -f /tmp/oci_private_key.pem
    rm -f /tmp/ssh_private_key
    log_success "정리가 완료되었습니다."
}

# 메인 함수
main() {
    log_info "🚀 PyLadies Seoul Oracle Cloud 배포 시작"
    
    # 환경 변수 확인
    check_environment
    
    # 인프라 배포
    deploy_infrastructure
    
    # 애플리케이션 배포
    deploy_application
    
    # 배포 검증
    if verify_deployment; then
        log_success "🎉 배포가 성공적으로 완료되었습니다!"
    else
        log_error "💥 배포 검증에 실패했습니다."
        exit 1
    fi
    
    # 정리
    cleanup
}

# 트랩 설정 (스크립트 종료 시 정리)
trap cleanup EXIT

# 인자가 있으면 개별 함수 실행
if [[ $# -gt 0 ]]; then
    case "$1" in
        "check")
            check_environment
            ;;
        "infrastructure")
            deploy_infrastructure
            ;;
        "application")
            deploy_application
            ;;
        "verify")
            verify_deployment
            ;;
        *)
            echo "사용법: $0 [check|infrastructure|application|verify]"
            exit 1
            ;;
    esac
else
    # 인자가 없으면 전체 배포 실행
    main
fi