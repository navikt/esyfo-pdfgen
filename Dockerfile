FROM ghcr.io/navikt/pdfgenrs:1.0.61@sha256:d2aaa4b33138411a1b4cb13c83315523b7aaf8928ecf7b3f48496d0bac9462c9 AS production

COPY templates /app/templates
COPY lib /app/lib
COPY resources /app/resources

FROM production AS development

COPY data /app/data
ENV DEV_MODE=true
