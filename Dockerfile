FROM ghcr.io/navikt/pdfgenrs:1.0.64@sha256:f30b73829a953f04954ce04b97d88a5153ad076ff3d1a6afaa58c2cc42fd7e57 AS production

COPY templates /app/templates
COPY lib /app/lib
COPY resources /app/resources

FROM production AS development

COPY data /app/data
ENV DEV_MODE=true
