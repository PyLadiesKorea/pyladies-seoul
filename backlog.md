# PyLadies Seoul Technical Backlog

## 목적
- 현재 로컬 상태를 기준으로 운영 안정성, 유지보수성, 배포 신뢰성을 빠르게 끌어올린다.
- 단기적으로는 `P0/P1` 리스크를 제거하고, 중기적으로 아키텍처 중복을 줄인다.

## 우선순위 기준
- `P0`: 배포 실패/런타임 오류/데이터 손상 위험
- `P1`: 운영 리스크 높음, 장애 시 복구 비용 큼
- `P2`: 유지보수성/성능/가독성 개선

---

## P0 (즉시)

### BL-001 CI 파이프라인 실행 불가 항목 정리
- 문제
  - `.github/workflows/ci.yml`에서 `npm run lint` 호출하지만 `package.json`에 해당 스크립트가 없음.
  - `jest` 설정의 `static/js/test-setup.js` 파일이 없음.
  - 배포 워크플로우가 없는 `Dockerfile.prod`를 참조.
- 작업
  - `package.json`에 `lint` 스크립트 추가 (`lint:js` + `lint:css` 조합).
  - `static/js/test-setup.js` 파일 추가 또는 Jest 설정에서 제거.
  - 워크플로우의 Dockerfile 경로를 실제 파일로 수정.
  - `deploy-production.yml`의 workflow 재사용 방식 점검(`workflow_call` 방식으로 바꾸거나 일반 step으로 치환).
- 완료 기준
  - GitHub Actions `ci.yml`이 green.
  - `npm test`, `npm run lint`, Docker build 단계 모두 통과.
- 예상 난이도: 중

### BL-002 Member “Load More” AJAX 구조 수정
- 문제
  - `ListView.get_context_data()`에서 `JsonResponse`를 반환하는 구조로, CBV 계약 위반 가능성이 큼.
- 작업
  - AJAX 전용 엔드포인트를 함수뷰 또는 별도 `View`로 분리.
  - `MemberListView`는 항상 context dict만 반환.
  - `member_list.js`에서 새 API URL 호출하도록 변경.
- 완료 기준
  - 일반 페이지 렌더링과 AJAX 페이징이 모두 정상 동작.
  - 회귀 테스트(또는 수동 테스트 시나리오) 추가.
- 예상 난이도: 중

### BL-003 테스트 스위트와 실제 코드 구조 정합화
- 문제
  - 테스트가 존재하지 않는 모듈(`apps.core`, `apps.home`, `apps.common.permissions`, `apps.common.forms`)을 참조.
- 작업
  - 실제 구조에 맞게 테스트 재작성 또는 불필요 테스트 제거.
  - `tests/test_settings.py`의 앱 목록을 현재 아키텍처 기준으로 수정.
- 완료 기준
  - `python manage.py test --settings=config.settings.testing` 실행 가능.
  - 최소 smoke 테스트가 실제 앱 구조를 검증.
- 예상 난이도: 중~상

---

## P1 (단기)

### BL-004 Connect 페이지의 GET 시점 데이터 생성 제거
- 문제
  - 페이지 조회(GET) 중 `FAQ.setup_initial_data()`, `ContributeMethod.setup_initial_data()`, `Member.setup_official_social_links()` 수행.
- 작업
  - 초기 데이터 로직을 `data migration` 또는 관리 커맨드로 이동.
  - 뷰에서는 조회만 수행하도록 변경.
- 완료 기준
  - GET 요청으로 DB write가 발생하지 않음.
  - 초기 데이터 세팅은 배포/운영 절차로 독립.
- 예상 난이도: 중

### BL-005 조회수 카운트 동시성 안전화
- 문제
  - `view_count += 1` 방식은 동시 요청에서 카운트 유실 가능.
- 작업
  - `F('view_count') + 1` 기반 원자적 업데이트로 변경.
  - 필요 시 `select_for_update`/별도 집계 테이블 전략 검토.
- 완료 기준
  - 동시 요청 환경에서도 카운트 유실 없음.
- 예상 난이도: 중

### BL-006 API 예외 처리 표준화
- 문제
  - 광범위 `except Exception` + 에러 문자열 직접 반환.
- 작업
  - 예상 가능한 예외만 명시적으로 처리.
  - 사용자 응답은 표준 에러 메시지, 상세 스택은 서버 로그로 분리.
  - 공통 API 에러 포맷 적용.
- 완료 기준
  - 민감한 내부 에러 메시지가 클라이언트에 노출되지 않음.
  - 장애 분석 가능한 구조화 로그 확보.
- 예상 난이도: 중

### BL-007 시간대 처리 일관화
- 문제
  - `datetime.now()` 사용으로 naive/aware 혼용 가능.
- 작업
  - 전부 `django.utils.timezone.now()`로 통일.
  - 날짜 필터 테스트 추가.
- 완료 기준
  - `USE_TZ=True` 환경에서 경고/오동작 없음.
- 예상 난이도: 하

### BL-008 검색/태그 필터 로직 중복 제거
- 문제
  - `Category`, `Search`, API 등에서 유사한 `Q()` 필터 코드 반복.
- 작업
  - `apps/content/services/querysets.py`(또는 manager/queryset)로 필터 함수 추출.
  - 공통 함수 재사용으로 파편화 제거.
- 완료 기준
  - 중복 필터 로직 축소, 필터 동작 단위 테스트 추가.
- 예상 난이도: 중

---

## P2 (중기)

### BL-009 Admin 노출면 단일화
- 문제
  - 동일 모델을 Django Admin + Wagtail Snippet + Wagtail ViewSet으로 중복 노출.
- 작업
  - 운영팀 사용 시나리오 기준으로 단일 admin 채널 선택.
  - 나머지 관리면 제거/비활성화.
- 완료 기준
  - 동일 엔터티의 관리 경로가 하나로 명확화.
  - 권한 정책 및 문서 갱신.
- 예상 난이도: 중~상

### BL-010 Settings 구조 정리 (`config/settings.py` vs `config/settings/`)
- 문제
  - 단일 파일 설정과 패키지 설정이 공존해 혼동 위험.
- 작업
  - 사용하지 않는 구 설정 파일 제거 또는 명시적 deprecated 처리.
  - `DJANGO_SETTINGS_MODULE` 가이드 문서화.
- 완료 기준
  - 설정 진입점이 한 가지로 정리됨.
- 예상 난이도: 하

### BL-011 랜덤 정렬/태그 집계 성능 개선
- 문제
  - `order_by('?')` 사용, 태그 카운트를 Python 메모리에서 계산.
- 작업
  - 랜덤 추천 전략 대체(사전 계산/샘플링).
  - 태그 집계를 DB aggregate로 전환.
- 완료 기준
  - 멤버/이벤트 목록 조회 성능 안정화.
- 예상 난이도: 중

### BL-012 관측성 강화 (로그/메트릭/알림)
- 문제
  - 예외가 숨겨지는 경향, 성능/에러 KPI가 체계화되어 있지 않음.
- 작업
  - 요청 ID, 구조화 로그, 핵심 비즈니스 지표(조회수, 검색량, contact 전송량) 계측.
  - Alert rule 정의(5xx 비율, 응답 지연, 배포 실패).
- 완료 기준
  - 장애 탐지와 원인 파악 리드타임 단축.
- 예상 난이도: 중~상

---

## 실행 순서 제안 (스프린트 기준)
- Sprint 1: BL-001, BL-002, BL-003
- Sprint 2: BL-004, BL-005, BL-006, BL-007
- Sprint 3: BL-008, BL-009, BL-010
- Sprint 4: BL-011, BL-012

## 운영 체크리스트
- 배포 전
  - CI green 확인
  - 마이그레이션 dry-run
  - rollback 절차 검증
- 배포 후
  - `/health/` 확인
  - 주요 페이지 smoke 테스트
  - 에러 로그/알림 30분 모니터링
