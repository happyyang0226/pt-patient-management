# 물리치료 환자관리 기록 포털 (pt-patient-management)

물리치료 교육용 환자관리 기록 웹앱 10개와 포털입니다. APTA 환자관리 모델(검진 → 평가 → 진단 → 예후·치료계획 → 중재 → 결과 → SOAP 노트 → 가정운동)을 따라 가상 사례로 연습합니다.

| 부위 | 경로 | 진단 가설 | 설문 |
|---|---|---|---|
| 어깨 | `/shoulder/` | 회전근띠 건병증, 전층 파열, 유착성 관절낭염, 앞쪽 불안정성 | SPADI, QuickDASH, ASES, PSFS |
| 팔꿈치 | `/elbow/` | 가쪽·안쪽 팔꿈치 힘줄병증, 팔꿈치굴 증후군, 목 연관통 | PRTEE, QuickDASH, 통증 없는 악력 |
| 손목 | `/wrist/` | 손목굴 증후군, 드퀘르뱅, 세모섬유연골 손상, 목 방사통 | PRWE, BCTQ, QuickDASH, 악력 |
| 목 | `/neck/` | 가동성 결손, 운동조절 장애, 경추성 두통, 방사통 | NDI, PSFS |
| 등 | `/thx/` | 기계적 등 통증, 갈비뼈 통증, 목 연관통, 압박골절 | ODI, PSFS |
| 허리 | `/lbp/` | 가동성 결손, 운동조절 장애, 방사통, 요추관 협착증 | ODI, PSFS |
| 엉치엉덩 | `/sij/` | 엉치엉덩관절 통증, 골반띠 통증, 엉덩관절·허리 원인 | ODI, PSFS |
| 엉덩관절 | `/hip/` | 골관절염, 충돌증후군, 큰돌기 통증 증후군, 허리 연관통 | LEFS, HOOS, PSFS |
| 무릎 | `/knee/` | 골관절염, 무릎넙다리 통증, 앞십자인대, 반달연골 | LEFS, KOOS, PSFS |
| 발목 | `/ankle/` | 가쪽 염좌, 만성 불안정성, 아킬레스힘줄병증, 발바닥근막염 | FAAM, CAIT, LEFS, PSFS |

## 구성
- 각 앱은 파일 하나(`index.html`)이고 빌드가 필요 없습니다.
- 작성 중인 기록은 브라우저(localStorage)에 저장됩니다. 학생이 로그인해 **제출**한 기록만 Supabase `subs` 표에 저장됩니다.
- 로그인: 각 앱 오른쪽 아래 버튼 → Supabase 이메일 가입·로그인. 학생은 자기 기록만, `admins` 표에 등록된 교수 계정은 모든 제출과 루브릭 채점을 볼 수 있습니다(행 수준 보안).
- 환자 이름은 받지 않고 환자 고유번호만 씁니다.
- AI 가상 환자와 Claude 음성은 Claude 안에서만 작동합니다. 웹 버전은 브라우저 음성(speechSynthesis)으로 운동을 읽어 줍니다.
- 설문 문항은 교육용 번역입니다. 연구에는 공식 한국어판을 쓰세요.

## 서버
- Supabase 프로젝트 `pt-patient-management` (서울). 스키마: `supabase/schema.sql`
- 교수 계정 등록: 가입한 뒤 `insert into public.admins(email) values ('이메일');`
