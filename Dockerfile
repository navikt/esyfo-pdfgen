FROM ghcr.io/navikt/pdfgenrs:1.0.66@sha256:4458f3755d1f3bc2c7ee9ee5f79a52a0dcfced3ee523c32be12a1a163c953f24 AS production

COPY templates /app/templates
COPY lib /app/lib
COPY resources /app/resources

FROM production AS development

COPY data /app/data
ENV DEV_MODE=true
