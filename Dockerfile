# 웹 빌드, API 빌드, 실행 이미지를 한 파일에서 만든다. 빌드 컨텍스트는 저장소 루트다.

# 베이스 이미지는 태그와 함께 digest 로 고정한다(index digest 확인: node 2026-11-19, temurin 2026-12-27)
FROM node:24.22.3-bookworm-slim@sha256:dc26ae92c9fb15cf6b1d63e20f0944b2efe0f115b20e00be48fb23fceb061c54 AS web
WORKDIR /src/web
COPY web/package.json web/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY web/ ./
RUN npm run build

FROM eclipse-temurin:21.0.13.1_2-jdk-noble@sha256:94b1944cddd1829ecf6adec6f7b0dd9eb8727320d91309cf053ee9429baf5630 AS api
WORKDIR /src/api
COPY api/gradlew api/settings.gradle.kts api/build.gradle.kts ./
COPY api/gradle gradle
RUN ./gradlew --no-daemon -q dependencies > /dev/null
COPY ontology /src/ontology
COPY api/src src
RUN ./gradlew --no-daemon -q bootJar

FROM eclipse-temurin:21.0.13.1_2-jre-noble@sha256:24993b031606539deb2743c4623a63285995177fcabbf8f99378a241dddab5f7
# 고정한 기반 이미지 이후에 나온 OS 보안 패치도 실행 이미지에 반영한다.
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --no-create-home workbench
WORKDIR /app
COPY --from=api /src/api/build/libs/*.jar /app/app.jar
COPY --from=web /src/web/dist /app/static
USER workbench
ENV SPRING_PROFILES_ACTIVE=prod \
    JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=70"
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
