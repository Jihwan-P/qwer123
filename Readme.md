# 뉴스 인사이트

AI 기반 뉴스 수집·요약·인사이트 생성·커뮤니티·구독 기능을 제공하는 서비스입니다.

## 구성요소
- `ingest/` : RSS/크롤러로 기사 수집·정제 후 Kafka `news_raw`에 발행.
- `ai-service/` : Kafka 워커 모음.  
  - `SummaryTagWorker` → `news_raw` 소비, 요약/태깅 생성, MySQL 저장, `news_enriched` 발행 (+ 필요 시 `news-insight-ready` 팬아웃).  
  - `InsightWorker` → `news-insight-request` 소비, 인사이트 생성/저장, `news-insight-ready/result` 발행.  
  - HotTopic 워커 → 최근 `question` 기반으로 `hot_topic` 테이블 갱신.  
  - HTTP API는 사용하지 않음.
- `web/backend/` : Spring Boot (세션 인증, REST API, Kafka 인사이트 완료 컨슈머, 구독/커뮤니티/결제).
- `web/frontend/` : React(Vite) SPA, `/api` 백엔드 호출.
- `docs/` : 아키텍처/ERD(`Diagram.md`), 엔드포인트(`API v1.md`).

## 파이프라인 요약
- 수집→정제: RSS/스케줄러 → 크롤링·클리닝 → Kafka `news_raw` → `SummaryTagWorker` → MySQL `news`, `tag`, `news_tag` 저장 + Kafka `news_enriched` (+ 옵션 `news-insight-ready`) → Elasticsearch 색인.
- 인사이트: 프론트엔드 `/api/es-request` → ES 검색 → 백엔드가 `news-insight-request` 발행 → `InsightWorker`가 LLM 호출·MySQL 저장 → `news-insight-ready/result` 발행 → 백엔드가 `question` 상태/인사이트 링크 갱신, `/api/insights/{id}` 제공.
- 핫토픽: 크론/루프 → 태그별 최근 `question` 집계 → LLM 생성·검증 → `hot_topic` 업서트 → `/api/domain/hot-topics` 노출.

## 디렉터리
```
ai-service/        # Kafka 워커, LLM 유닛
ingest/            # 수집·정제 파이프라인, Kafka 퍼블리셔
web/backend/       # Spring Boot (REST, Kafka 리스너, DB)
web/frontend/      # React 클라이언트
docs/              # 다이어그램, API 문서
scripts/, docker/  # 스크립트와 패키징
```

## 환경 변수(.env 예시)
```
NEWS_DB_HOST=...
NEWS_DB_PORT=3306
NEWS_DB_USER=...
NEWS_DB_PASSWORD=...
NEWS_DB_NAME=...

KAFKA_BOOTSTRAP_SERVERS=localhost:9092
KAFKA_RAW_TOPIC=news_raw
KAFKA_ENRICHED_TOPIC=news_enriched
KAFKA_INSIGHT_REQUEST_TOPIC=news-insight-request
KAFKA_INSIGHT_RESULT_TOPIC=news-insight-result
KAFKA_INSIGHT_READY_TOPIC=news-insight-ready

LLM_API_BASE_URL=...
LLM_API_KEY=...
LLM_SUMMARY_SYSTEM_PROMPT=...
LLM_TAGGING_SYSTEM_PROMPT=...
LLM_INSIGHT_SYSTEM_PROMPT=...
LLM_HOTTOPIC_SYSTEM_PROMPT=...
# 선택: GOOGLE_API_KEY, GOOGLE_INSIGHT_MODEL, GOOGLE_INSIGHT_ENABLE_SEARCH

ELASTICSEARCH_HOST=http://localhost:9200
ELASTICSEARCH_INDEX=news_enriched
```

## 실행 (개발)
1) Python 의존성 (루트):
```
python -m venv .venv && .\.venv\Scripts\activate
pip install -r requirements.txt
```
2) 수집:
```
python ingest/run_news_collector.py
```
3) 요약/태깅 워커:
```
cd ai-service
python run_summary_worker.py
```
4) 인사이트 워커:
```
python run_insight_worker.py
```
5) 핫토픽 워커(선택):
```
python run_hot_topic_worker.py
```
6) 백엔드:
```
cd web/backend
./gradlew bootRun
```
7) 프론트엔드:
```
cd web/frontend
npm install
npm run dev -- --host
```

자세한 구조/ERD는 `docs/Diagram.md`, 엔드포인트는 `docs/API v1.md`를 참고하세요.
