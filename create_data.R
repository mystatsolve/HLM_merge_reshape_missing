# ============================================================
# 파일명 : create_data.R
# 목  적 : HLM/MLM 분석용 2수준 예제 데이터 생성
#          - level1_students.csv : 1수준(학생) 데이터 100행
#          - level2_schools.csv  : 2수준(학교) 데이터 10행
# 실  행 : Rscript create_data.R  (또는 RStudio에서 Source)
# R 버전 : 4.x 이상 권장
# ============================================================

# 재현 가능한 난수 고정 (seed 변경 시 데이터 값이 달라짐)
set.seed(42)

# ============================================================
# [1수준] 학생 데이터 (n = 100명)
# ------------------------------------------------------------
# HLM에서 1수준(Level-1)은 분석의 기본 단위(개인·관측치)입니다.
# 각 학생은 school_id를 통해 2수준 학교 데이터와 연결됩니다.
#
# 변수 설명:
#   student_id  : 학생 고유 식별자 (1~100, 기본키)
#   school_id   : 소속 학교 ID (2수준 연결 외래키, 1~10)
#                 각 학교당 10명씩 균등 배분 (balanced design)
#   gender      : 성별 (0=남성, 1=여성) — 이진형 공변량
#   age         : 나이 (13~16세) — 정수형 공변량
#   math_score  : 수학 시험 점수 (정규분포, μ=70, σ=10)
#   read_score  : 읽기 시험 점수 (정규분포, μ=72, σ=9)
#   study_hours : 주당 총 공부 시간 (균등분포, 1~15시간)
#   ses         : 사회경제적 지위 (1=하위, 2=중위, 3=상위)
#                 — 순서형 변수, HLM에서 개인 수준 통제변수로 활용
# ============================================================

n_students <- 100   # 전체 학생 수
n_schools  <- 10    # 전체 학교 수 (1수준 단위를 묶는 집단 수)

level1 <- data.frame(
  # 기본키: 학생 고유 번호
  student_id  = 1:n_students,

  # 외래키: 학교 배정 (each = 10 → 학교당 10명 균등 배분)
  school_id   = rep(1:n_schools, each = n_students / n_schools),

  # 이진 공변량: 0/1 무작위 표본 추출 (복원 추출)
  gender      = sample(0:1, n_students, replace = TRUE),

  # 연속형 공변량: 13~16세 정수 균등 표본
  age         = sample(13:16, n_students, replace = TRUE),

  # 종속변수 후보: 정규분포에서 생성, 소수점 1자리 반올림
  math_score  = round(rnorm(n_students, mean = 70, sd = 10), 1),
  read_score  = round(rnorm(n_students, mean = 72, sd = 9),  1),

  # 연속형 공변량: 균등분포 1~15시간, 소수점 1자리
  study_hours = round(runif(n_students, min = 1, max = 15),  1),

  # 순서형 공변량: 1·2·3 중 무작위 선택 (복원 추출)
  ses         = sample(1:3, n_students, replace = TRUE)
)

# CSV 저장 (row.names=FALSE: 행 번호 열 제외)
write.csv(level1, "level1_students.csv", row.names = FALSE)
cat("level1_students.csv 생성 완료 -", nrow(level1), "행\n")


# ============================================================
# [2수준] 학교 데이터 (n = 10개교)
# ------------------------------------------------------------
# HLM에서 2수준(Level-2)은 1수준 단위를 묶는 집단(맥락) 변수입니다.
# 학교 수준 변수는 집단 간 차이(between-group variance)를 설명합니다.
#
# 변수 설명:
#   school_id    : 학교 고유 식별자 (1~10, 기본키 / 1수준 연결키)
#   school_type  : 학교 유형 (1=공립, 2=사립) — 이진형 집단 변수
#   region       : 지역 구분 (urban=도시, rural=농촌) — 범주형
#   class_size   : 학급 평균 학생 수 (20~35명) — 연속형 맥락 변수
#   teacher_exp  : 교사 평균 경력 (3~20년, 균등분포) — 집단 수준 예측변수
#   budget_index : 학교 예산 지수 (50~100점, 균등분포)
#                  — 높을수록 교육 자원이 풍부함을 의미하는 지표
# ============================================================

level2 <- data.frame(
  # 기본키: 학교 고유 번호 (level1의 school_id 와 1:1 대응)
  school_id    = 1:n_schools,

  # 이진형: 공립(1) vs 사립(2) 무작위 배정
  school_type  = sample(1:2, n_schools, replace = TRUE),

  # 범주형: 도시/농촌 무작위 배정
  region       = sample(c("urban", "rural"), n_schools, replace = TRUE),

  # 연속형 집단 변수: 정수형 학급 규모
  class_size   = sample(20:35, n_schools, replace = TRUE),

  # 연속형 집단 변수: 경력(년), 소수점 1자리
  teacher_exp  = round(runif(n_schools, min = 3,  max = 20),  1),

  # 연속형 집단 변수: 예산 지수, 소수점 1자리
  budget_index = round(runif(n_schools, min = 50, max = 100), 1)
)

# CSV 저장
write.csv(level2, "level2_schools.csv", row.names = FALSE)
cat("level2_schools.csv 생성 완료 -", nrow(level2), "행\n")


# ============================================================
# 데이터 구조 미리보기
# ------------------------------------------------------------
# HLM 분석 전 데이터 구조 확인:
#   - 1수준 n = 100, 2수준 n = 10 (각 집단 크기 = 10명으로 균형)
#   - school_id 가 두 데이터셋의 공통키 역할
#   - merge(level1, level2, by="school_id") 로 분석용 통합 데이터 생성
# ============================================================
cat("\n[1수준 - 학생 데이터 상위 6행]\n")
print(head(level1))

cat("\n[2수준 - 학교 데이터 전체]\n")
print(level2)

# ------------------------------------------------------------
# HLM 분석 예시 (lme4 패키지)
# ------------------------------------------------------------
# library(lme4)
# dat <- merge(level1, level2, by = "school_id")
#
# # 무조건 모형 (ICC 확인)
# m0 <- lmer(math_score ~ 1 + (1 | school_id), data = dat, REML = FALSE)
# summary(m0)
# performance::icc(m0)   # 학교 간 분산 비율
#
# # 무선절편 모형 (1수준 예측변수 추가)
# m1 <- lmer(math_score ~ study_hours + ses + (1 | school_id), data = dat)
# summary(m1)
#
# # 무선기울기 모형 (study_hours 기울기도 학교마다 다르게)
# m2 <- lmer(math_score ~ study_hours + ses +
#              budget_index + (study_hours | school_id), data = dat)
# summary(m2)
# ------------------------------------------------------------
