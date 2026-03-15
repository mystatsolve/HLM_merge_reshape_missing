# HLM Data Prep — Merge · Reshape · Missing Value Tool

> **HLM/MLM 분석을 위한 데이터 전처리 웹 앱**
> CSV를 업로드하면 브라우저 안에서 Merge, Reshape, 결측값 처리까지 완결됩니다.
> 서버 설치 없이 `index.html` 파일을 열기만 하면 즉시 사용할 수 있습니다.

---

## 목차

1. [개요](#개요)
2. [주요 기능](#주요-기능)
3. [파일 구조](#파일-구조)
4. [빠른 시작](#빠른-시작)
5. [기능 상세](#기능-상세)
   - [Merge (1×2수준 결합)](#1-merge-12수준-결합)
   - [Reshape (Wide ↔ Long)](#2-reshape-wide--long)
   - [Merge + Reshape](#3-merge--reshape)
   - [Append (행 추가)](#4-append-행-추가)
   - [결측값 처리](#5-결측값-처리)
6. [예제 데이터 생성](#예제-데이터-생성)
7. [기술 스택](#기술-스택)
8. [Python 패키지 요구사항](#python-패키지-요구사항)

---

## 개요

HLM(Hierarchical Linear Model) / MLM(Multi-Level Model) 분석에서 가장 많은 시간을 차지하는 것은 데이터 준비 단계입니다.
이 앱은 다음 작업을 **클릭 몇 번**으로 처리합니다.

| 문제 | 해결 |
|------|------|
| 1수준(개인)·2수준(집단) 데이터가 별도 파일 | **Merge** — 공통키로 결합 |
| 반복측정 데이터가 Wide/Long 형식으로 뒤섞임 | **Reshape** — pivot_longer / pivot_wider |
| 병합 후 바로 Long형으로 변환 필요 | **Merge + Reshape** 통합 파이프라인 |
| 여러 시점 데이터를 한 파일로 쌓기 | **Append** — 행 방향 결합 (bind_rows) |
| 결측값이 있어 분석 전 처리 필요 | **결측값 처리** — 패턴 진단 → 방법 추천 → 대체 실행 → Python 코드 생성 |

---

## 주요 기능

### 🔗 Merge
- **시각적 키 매퍼**: 드래그/클릭으로 두 데이터셋의 공통키 컬럼 선택
- **다중 키 지원**: 복합키(composite key) 조인
- **4가지 조인 방식**: `left_join` / `inner_join` / `full_join` / `anti_join`
- **사전 진단**: 키 타입 불일치, 공백/대소문자 차이, 2수준 중복키 자동 감지 + 원클릭 수정

### 🔄 Reshape
- **Wide → Long** (`pivot_longer` 상당): 여러 열을 행으로 변환
- **Long → Wide** (`pivot_wider` 상당): 범주값을 열로 확장
- **사전 진단**: ID 컬럼 오류, 접두사 불일치, 불균형 설계 감지 + 자동 수정

### 🚀 Merge + Reshape
- 1×2수준 Merge 후 즉시 Wide→Long 변환
- HLM용 반복측정(panel) 데이터 준비를 단일 파이프라인으로 처리

### ➕ Append
- 여러 CSV 파일을 한 번에 업로드해 행 방향 결합
- 컬럼 불일치 자동 탐지 (누락 컬럼은 NA로 채움)

### 🩹 결측값 처리
| 단계 | 내용 |
|------|------|
| **요약** | 전체 결측 수, 결측률, 완전 관측 행 비율, 컬럼별 평균·중앙값 |
| **패턴 분석** | 결측 패턴 히트맵 / φ 상관 행렬 / 행별 결측 분포 / MCAR·MAR·MNAR 자동 진단 |
| **방법 추천** | 진단 결과에 따른 최적 방법 자동 추천 (앱 내 직접 적용) |
| **대체 실행** | 컬럼별 방법 선택 후 브라우저에서 즉시 실행 |
| **Python 코드** | 처리 결과와 동일한 pandas/sklearn Python 코드 자동 생성 |

#### 지원하는 대체 방법
| 방법 | 설명 | 추천 상황 |
|------|------|-----------|
| 평균 대체 | 결측률 < 5%, MCAR | 빠른 탐색 단계 |
| 중앙값 대체 | 이상치 있는 연속형 | MCAR, 분포 왜곡 시 |
| 최빈값 대체 | 범주형 변수 | MCAR |
| 0 / 지정값 대체 | 명확한 기본값이 있을 때 | 도메인 지식 활용 |
| 전방/후방 채우기 | 시계열·패널 | 단조 결측 |
| 선형 보간 | 연속 시계열 | 규칙적 시간 간격 |
| KNN 대체 | 변수 간 관계 반영 | MCAR/MAR |
| **회귀 대체 (PMM 근사)** | 가장 상관 높은 예측변수로 OLS → PMM | **MAR 권장** |
| **Hot Deck** | 관측값 중 무작위 기증자 | MNAR 고위험 시 참고 |
| 결측 행 제거 | listwise deletion | 결측률 매우 낮을 때 |

---

## 파일 구조

```
merge/
├── index.html              # 전체 앱 (HTML + CSS + JavaScript, 단일 파일)
├── create_data.R           # 예제 데이터 생성 스크립트 (R)
├── level1_students.csv     # 예제 1수준 데이터 (학생 100명)
├── level2_schools.csv      # 예제 2수준 데이터 (학교 10개)
└── README.md               # 이 문서
```

### index.html 내부 구조

```
<head>         CSS 스타일 (CSS 변수 기반 다크 사이드바 레이아웃)
<body>
  #sidebar     네비게이션 (Merge / Reshape / Merge+Reshape / Append / 결측값 처리)
  #main
    page-merge      1×2수준 Merge 페이지
    page-reshape    Wide↔Long Reshape 페이지
    page-combined   Merge+Reshape 통합 페이지
    page-append     행 추가(Append) 페이지
    page-impute     결측값 처리 페이지 (DOMContentLoaded에서 동적 생성)

<script>  블록 1 — page-impute HTML 주입 + initImpute() 호출
<script>  블록 2 — 공통 헬퍼, 추천 엔진, 패턴 분석, 대체 엔진
<script>  블록 3 — 전역 상태(S), 네비게이션, CSV 파서, Merge/Reshape 엔진, KeyMapper
```

---

## 빠른 시작

### 앱 실행

설치 불필요. 브라우저에서 파일을 열기만 하면 됩니다.

```bash
# Windows
start index.html

# macOS
open index.html

# Linux
xdg-open index.html
```

> Chrome / Edge / Firefox 최신 버전 권장.
> CDN에서 PapaParse 5.4.1을 로드하므로 첫 실행 시 인터넷 연결 필요.

### 예제 데이터로 테스트

```bash
# R 설치 필요 (R 4.x 이상)
Rscript create_data.R
```

생성 파일:
- `level1_students.csv` — 학생 100명 (student_id, school_id, gender, age, math_score, read_score, study_hours, ses)
- `level2_schools.csv` — 학교 10개 (school_id, school_type, region, class_size, teacher_exp, budget_index)

---

## 기능 상세

### 1. Merge (1·2수준 결합)

**사용 방법**
1. "1수준 데이터"에 `level1_students.csv` 업로드
2. "2수준 데이터"에 `level2_schools.csv` 업로드
3. 키 매퍼에서 `school_id ↔ school_id` 클릭하여 공통키 연결
4. 조인 방식 선택 (기본: left_join)
5. ▶ Merge 실행 → 결과 미리보기 → CSV 다운로드

**진단 및 자동 수정**

| 문제 유형 | 자동 감지 | 수정 버튼 |
|-----------|-----------|-----------|
| 키 타입 불일치 (숫자 vs 문자) | ✅ | ✅ 타입 통일 |
| 공백·대소문자 차이 | ✅ | ✅ 정리 |
| 2수준 중복 키 | ✅ | ✅ 첫 행 유지 |
| 키 컬럼 누락 | ✅ | — |

### 2. Reshape (Wide ↔ Long)

**Wide → Long (pivot_longer)**
```
Before (wide):
student_id | score_t1 | score_t2 | score_t3

After (long):
student_id | time | score
```

**Long → Wide (pivot_wider)**
```
Before (long):
student_id | subject | score

After (wide):
student_id | score_math | score_reading
```

### 3. Merge + Reshape

1수준·2수준 데이터를 Merge한 직후 Wide→Long으로 변환합니다.
반복측정 HLM 데이터(시점별 점수가 Wide 형식)를 분석용 Long 형식으로 일괄 변환할 때 사용합니다.

### 4. Append (행 추가)

- 여러 파일을 동시에 업로드해 `bind_rows` 방식으로 결합
- 컬럼 불일치가 있어도 NA로 채워서 결합 가능
- 출처 컬럼(`_source`) 자동 추가 옵션

### 5. 결측값 처리

**처리 흐름**

```
CSV 업로드
    ↓
① 결측값 요약 (컬럼별 결측 수·비율·평균·중앙값)
    ↓
② 패턴 분석
   · TAB1: 히트맵 (결측=🟥 관측=🟩)
   · TAB2: φ 상관 행렬 (공동 결측 패턴 상관)
   · TAB3: 행별 결측 수 분포
   · TAB4: MCAR / MAR / MNAR 자동 진단
   · TAB5: Python 분석 코드
    ↓
③ 진단 기반 방법 추천 (▶ 앱에서 적용 버튼)
    ↓
④ 컬럼별 방법 세부 조정
    ↓
⑤ ▶ 결측값 처리 실행
    ↓
⑥ 결과 미리보기 + Python 코드 확인 + CSV 다운로드
```

**MCAR/MAR/MNAR 진단 원리**

- **Cohen's d**: 특정 컬럼이 결측인 행과 관측인 행의 다른 수치형 변수 평균 차이를 pooled SD로 표준화
  - d < 0.2 → 모든 쌍에서 차이 없음 → **MCAR 가능성**
  - d ≥ 0.2 → 결측 여부가 다른 변수와 관련 → **MAR 가능성**
- **단조 결측(Monotone)**: 앞 컬럼 결측이면 이후 컬럼도 결측인 패턴 감지 → 시계열 탈락 가능성

---

## 예제 데이터 생성

`create_data.R`은 2수준 HLM 예제 데이터를 생성합니다.

### 1수준: 학생 (level1_students.csv)

| 변수 | 타입 | 범위 | 설명 |
|------|------|------|------|
| student_id | integer | 1–100 | 학생 고유 ID (기본키) |
| school_id | integer | 1–10 | 소속 학교 ID (외래키) |
| gender | binary | 0/1 | 성별 (0=남, 1=여) |
| age | integer | 13–16 | 나이 |
| math_score | numeric | ~N(70,10) | 수학 점수 |
| read_score | numeric | ~N(72,9) | 읽기 점수 |
| study_hours | numeric | Uniform(1,15) | 주당 공부 시간 |
| ses | ordinal | 1/2/3 | 사회경제적 지위 |

### 2수준: 학교 (level2_schools.csv)

| 변수 | 타입 | 범위 | 설명 |
|------|------|------|------|
| school_id | integer | 1–10 | 학교 고유 ID (기본키) |
| school_type | binary | 1/2 | 학교 유형 (1=공립, 2=사립) |
| region | character | urban/rural | 지역 |
| class_size | integer | 20–35 | 평균 학급 규모 |
| teacher_exp | numeric | Uniform(3,20) | 교사 평균 경력(년) |
| budget_index | numeric | Uniform(50,100) | 학교 예산 지수 |

### 공통키: `school_id`

```r
# Merge 예시
dat <- merge(level1, level2, by = "school_id")

# HLM (lme4)
library(lme4)
m0 <- lmer(math_score ~ 1 + (1 | school_id), data = dat)
performance::icc(m0)  # 학교 간 분산 비율 확인
```

---

## 기술 스택

| 항목 | 내용 |
|------|------|
| 언어 | Vanilla JavaScript (ES2020+), HTML5, CSS3 |
| 외부 라이브러리 | [PapaParse 5.4.1](https://www.papaparse.com/) — CSV 파싱 (CDN) |
| 렌더링 | Canvas API (히트맵, 상관 행렬, 막대 차트) |
| 상태 관리 | 전역 `S` 객체 + 클로저 기반 페이지별 상태 |
| 설치 요구사항 | **없음** — 브라우저만 있으면 실행 가능 |

### 핵심 알고리즘

#### KNN 대체
유클리드 거리 기반 K=5 이웃의 거리 역수 가중 평균으로 결측 대체.
거리 0인 이웃은 완전 일치로 처리.

#### 회귀 대체 (PMM 근사)
1. 피어슨 |r| 기준으로 최적 예측변수 선택
2. 완전 관측 케이스로 단순 OLS (slope, intercept) 추정
3. 결측 행의 예측값(ŷ)과 가장 가까운 실제 관측값 K=5개 중 무작위 선택 (PMM)
4. 위 과정 3회 반복으로 수렴

#### φ(파이) 계수
두 이진 결측 벡터 간 상관계수. 값이 1에 가까울수록 두 컬럼이 함께 결측되는 경향.

---

## Python 패키지 요구사항

앱이 생성하는 Python 코드를 실행하려면 아래 패키지가 필요합니다.

```bash
pip install pandas numpy scikit-learn missingno matplotlib pyampute
```

| 패키지 | 용도 |
|--------|------|
| `pandas` | 데이터 조작, 결측 처리 (fillna, ffill, interpolate) |
| `numpy` | 수치 연산 |
| `scikit-learn` | KNNImputer, IterativeImputer (MICE 상당) |
| `missingno` | 결측 패턴 시각화 (matrix, heatmap, bar, dendrogram) |
| `matplotlib` | 시각화 |
| `pyampute` | Little's MCAR 검정 |

---

## 라이선스

MIT License — 자유롭게 사용·수정·배포 가능합니다.
