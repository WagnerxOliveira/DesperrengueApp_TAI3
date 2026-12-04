# syntax=docker/dockerfile:1.7
# Multi-stage hardened container for Desperrengue Zero-Trust KYC & Smart Split Engine (ENG-11)

FROM python:3.12-slim-bookworm AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /build

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./
RUN python -m venv /opt/venv \
    && /opt/venv/bin/pip install --upgrade pip wheel \
    && /opt/venv/bin/pip install --no-cache-dir -r requirements.txt


FROM python:3.12-slim-bookworm AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH" \
    KYC_ENV="production"

RUN apt-get update \
    && apt-get install -y --no-install-recommends libglib2.0-0 libgl1 ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 kycgroup \
    && useradd --uid 10001 --gid kycgroup --create-home --shell /usr/sbin/nologin kycuser

WORKDIR /srv/kyc_engine

COPY --from=builder /opt/venv /opt/venv
COPY --chown=kycuser:kycgroup app ./app
RUN mkdir -p /srv/kyc_engine/certs/icp_brasil \
    && chown -R kycuser:kycgroup /srv/kyc_engine

USER kycuser

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/healthz', timeout=3)" || exit 1

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080", "--no-access-log"]
