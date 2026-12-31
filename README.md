# QA Lab — Juice Shop

[![CI](https://github.com/Richardaza10/qa-lab-juiceshop/actions/workflows/ci.yml/badge.svg)](https://github.com/Richardaza10/qa-lab-juiceshop/actions/workflows/ci.yml)

## Qué es
Pruebas automatizadas sobre OWASP Juice Shop: healthcheck, accesibilidad de la página home y desempeño HTTP.
El repositorio combina Playwright, Cucumber y Screenplay para las pruebas funcionales, y k6 para las pruebas de carga.

## Stack y versiones
- Node.js 22 (CI).
- `typescript` ^5.9.3, `tsx` ^4.23.15, `@types/node` ^26.6.5.
- `playwright` y `@playwright/test` ^1.64.1; `@cucumber/cucumber` ^13.3.0; `@axe-core/playwright` ^4.14.1.
- k6 instalado con `grafana/setup-k6-action@v1` (sin versión fijada en el repositorio).
- OWASP Juice Shop `v20.4.0` en `docker-compose.yml`.

## Requisitos
- Node.js 22 o superior: https://nodejs.org/
- Docker con Compose: https://docs.docker.com/compose/
- k6: https://grafana.com/docs/k6/latest/

## Cómo se ejecuta

### Healthcheck
```sh
docker compose up -d
cd tests && npm ci && npx playwright install chromium
export BASE_URL=http://localhost:3000
npx cucumber-js features/healthcheck.feature
```

### Accesibilidad
```sh
docker compose up -d
cd tests && npm ci && npx playwright install chromium
export BASE_URL=http://localhost:3000
npx cucumber-js features/a11y.feature
```

### Performance smoke
```sh
docker compose up -d
mkdir -p tests/reports
k6 run -e BASE_URL=http://localhost:3000 \
  --summary-export=tests/reports/k6-smoke.json \
  performance/smoke.js
```

### Performance carga
```sh
docker compose up -d
mkdir -p reports
k6 run -e BASE_URL=http://localhost:3000 \
  --summary-export=reports/load.json \
  performance/load.js
```

## Estructura
```text
.
├── .github/workflows/{ci,performance}.yml
├── docker-compose.yml
├── performance/{smoke,load}.js
└── tests/
    ├── features/{healthcheck,a11y}.feature
    ├── step-definitions/
    └── screenplay/
```

## Qué se prueba
- Healthcheck: que Juice Shop cargue y monte `app-root` en la página inicial.
- Accesibilidad: auditoría de la home con axe (`wcag2a` y `wcag2aa`); falla si hay violaciones de nivel A y guarda `tests/reports/a11y.json`.
- Performance: `GET /` con k6; smoke con 3 VUs durante 30 s y carga con etapas hasta 10 VUs; ambos exigen `p(95)<500 ms`, tasa de fallos `<0.01` y respuesta 200.

## CI
- [ci.yml](.github/workflows/ci.yml) corre en cada pull request y en push a `main`: instala dependencias, instala Chromium, levanta Juice Shop con Docker Compose, ejecuta healthcheck, accesibilidad y smoke de k6, y publica evidencias y logs.
- [performance.yml](.github/workflows/performance.yml) es manual (`workflow_dispatch`): permite elegir `smoke` o `load` (por defecto `load`) y publica el reporte de k6.

## Decisiones
- Playwright, Cucumber y Screenplay con TypeScript y `tsx`: el feature describe el flujo, las tareas y páginas quedan separadas y no hay paso de compilación.
- `BASE_URL` es configurable y tiene valor por defecto en `test.setup.ts`; el pipeline inyecta `http://localhost:3000` para no fijar la URL en los tests.
- Juice Shop queda fijado en `v20.4.0` en `docker-compose.yml` para usar la misma versión en local y en CI.

## Limitaciones
- El healthcheck no inicia sesión ni recorre flujos de negocio; solo verifica que la app monte en la home.
- La auditoría de accesibilidad cubre solo la página home y solo hace fallar la ejecución por violaciones `wcag2a`; las de `wcag2aa` se reportan pero no bloquean.
- Las pruebas de performance solo hacen `GET /` sin autenticación ni flujos de negocio.
