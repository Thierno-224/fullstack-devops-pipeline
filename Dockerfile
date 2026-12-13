FROM node:24.23.0-bookworm-slim AS front-build

WORKDIR /src

COPY ./front/package-lock.json ./front/package.json ./

RUN npm ci

COPY ./front /src

RUN npm run build -- --optimization

FROM eclipse-temurin:21-jdk AS back-build

WORKDIR /src

COPY ./back /src

RUN --mount=type=cache,target=/root/.gradle ./gradlew build

FROM caddy:2-alpine AS front

COPY --from=front-build /src/dist/microcrm/browser /app/front

COPY misc/docker/Caddyfile /etc/caddy/Caddyfile

FROM eclipse-temurin:21-jre AS back

COPY --from=back-build /src/build/libs/microcrm-0.0.1-SNAPSHOT.jar /app/back/microcrm-0.0.1-SNAPSHOT.jar

WORKDIR /app

EXPOSE 8080

CMD ["java", "-jar", "/app/back/microcrm-0.0.1-SNAPSHOT.jar"]