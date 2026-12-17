FROM ghcr.io/navikt/pdfgenrs:1.0.63@sha256:e8496e0f958445878a99e9c34a525d1fa1a97a746c54c4bc2d1b29c64d021142 AS production

COPY templates /app/templates
COPY lib /app/lib
COPY resources /app/resources

FROM production AS development

COPY data /app/data
ENV DEV_MODE=true
