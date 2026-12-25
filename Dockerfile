FROM ghcr.io/navikt/pdfgenrs:1.0.65@sha256:49bd1770a9e267f804c575bef60e32c2ae210d508b9db6f1e18927b99fdbdfe3 AS production

COPY templates /app/templates
COPY lib /app/lib
COPY resources /app/resources

FROM production AS development

COPY data /app/data
ENV DEV_MODE=true
