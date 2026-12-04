"""Unit & Integration tests for ENG-11 hardening:
- Real default Gemini model IDs (`gemini-2.5-flash` / `gemini-2.5-pro`)
- Mandatory `internal_service_key` in `environment == "production"`
- Constant-time `X-Internal-Service-Key` enforcement across `/v1/*` while keeping `/healthz` public
- Multi-stage non-root `Dockerfile` structural invariants
"""

from __future__ import annotations

from pathlib import Path
from fastapi.testclient import TestClient
import pytest

from app.core.config import KYCZeroTrustSettings
from app.main import create_kyc_app


def test_default_gemini_model_ids_are_real_production_models() -> None:
    cfg = KYCZeroTrustSettings(environment="homologation")
    assert cfg.argon_model_id == "gemini-2.5-flash"
    assert cfg.carbon_model_id == "gemini-2.5-pro"


def test_production_requires_non_empty_internal_service_key() -> None:
    with pytest.raises(ValueError, match="KYC_INTERNAL_SERVICE_KEY"):
        KYCZeroTrustSettings(
            environment="production",
            master_kek_hex="b2" * 32,
            cpf_pepper_secret="prod-pepper-secret-2026",
            session_hmac_secret="prod-session-hmac-secret-2026",
            supabase_webhook_secret="prod-supabase-wh-secret-2026",
            supabase_webhook_url="https://prod.supabase.co/functions/v1/kyc-carbon-webhook",
            gemini_api_key="prod-gemini-key",
            internal_service_key="",
        )

    with pytest.raises(ValueError, match="KYC_INTERNAL_SERVICE_KEY"):
        KYCZeroTrustSettings(
            environment="production",
            master_kek_hex="b2" * 32,
            cpf_pepper_secret="prod-pepper-secret-2026",
            session_hmac_secret="prod-session-hmac-secret-2026",
            supabase_webhook_secret="prod-supabase-wh-secret-2026",
            supabase_webhook_url="https://prod.supabase.co/functions/v1/kyc-carbon-webhook",
            gemini_api_key="prod-gemini-key",
            internal_service_key="too-short",
        )


def test_x_internal_service_key_constant_time_enforcement_on_v1_routes() -> None:
    secret_key = "dsp-internal-svc-key-2026-hardened"
    cfg = KYCZeroTrustSettings(
        environment="homologation",
        internal_service_key=secret_key,
    )
    app = create_kyc_app(settings=cfg)

    with TestClient(app) as client:
        # 1. /healthz remains unauthenticated for container probes
        health = client.get("/healthz")
        assert health.status_code == 200
        assert health.json()["status"] == "ok"

        # 2. Missing X-Internal-Service-Key on /v1/* -> 401
        r_missing_init = client.post(
            "/v1/kyc/session/init",
            json={"user_id": "11111111-2222-4333-8444-555555555555"},
        )
        assert r_missing_init.status_code == 401

        r_missing_verify = client.post("/v1/kyc/verify-full", data={})
        assert r_missing_verify.status_code == 401

        r_missing_invoice = client.post("/v1/smart-split/verify-invoice", data={})
        assert r_missing_invoice.status_code == 401

        # 3. Wrong X-Internal-Service-Key -> 403
        r_wrong = client.post(
            "/v1/kyc/session/init",
            json={"user_id": "11111111-2222-4333-8444-555555555555"},
            headers={"X-Internal-Service-Key": "wrong-service-key-value-2026"},
        )
        assert r_wrong.status_code == 403

        # 4. Valid X-Internal-Service-Key -> 200
        r_ok = client.post(
            "/v1/kyc/session/init",
            json={"user_id": "11111111-2222-4333-8444-555555555555"},
            headers={"X-Internal-Service-Key": secret_key},
        )
        assert r_ok.status_code == 200
        assert "session_nonce" in r_ok.json()


def test_dockerfile_is_multistage_and_runs_as_non_root() -> None:
    dockerfile_path = Path(__file__).resolve().parents[1] / "Dockerfile"
    assert dockerfile_path.is_file(), "kyc_engine/Dockerfile must exist"
    content = dockerfile_path.read_text(encoding="utf-8")
    assert "FROM python:" in content and "AS builder" in content
    assert "AS runtime" in content
    assert "USER kycuser" in content
    assert "HEALTHCHECK" in content
