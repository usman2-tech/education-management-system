"""
MODULE: AI Microservice Perimeter Security - Regression Tests (SEC-003 Hardening)

PURPOSE:
Verifies that all internal AI microservice endpoints strictly enforce internal shared secret verification,
rejecting unauthorized public requests, missing secrets, and forged/invalid secrets with HTTP 401 Unauthorized.
"""

import pytest
from httpx import AsyncClient, ASGITransport
from src.main import app


@pytest.mark.asyncio
@pytest.mark.parametrize(
    "endpoint,payload",
    [
        ("/api/v1/chat", {"messages": [{"sender": "USER", "content": "Hi"}], "context": {"user_id": "u1", "role": "STUDENT"}}),
        ("/api/v1/copilot/lesson-plan", {"user_id": "t1", "role": "TEACHER", "parameters": {"topic": "Photosynthesis"}}),
        ("/api/v1/copilot/homework", {"user_id": "t1", "role": "TEACHER", "parameters": {"subject": "Math"}}),
        ("/api/v1/tutor/concept-explanation", {"user_id": "s1", "role": "STUDENT", "parameters": {"concept": "Algebra"}}),
        ("/api/v1/parent/academic-summary", {"user_id": "p1", "role": "PARENT", "parameters": {"student_id": "s1"}}),
    ],
)
async def test_endpoint_rejects_missing_secret(endpoint, payload):
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.post(endpoint, json=payload)
        assert response.status_code == 401
        assert "Invalid or missing internal service secret" in response.json().get("detail", "")


@pytest.mark.asyncio
@pytest.mark.parametrize(
    "endpoint,payload",
    [
        ("/api/v1/chat", {"messages": [{"sender": "USER", "content": "Hi"}], "context": {"user_id": "u1", "role": "STUDENT"}}),
        ("/api/v1/copilot/lesson-plan", {"user_id": "t1", "role": "TEACHER", "parameters": {"topic": "Photosynthesis"}}),
        ("/api/v1/tutor/concept-explanation", {"user_id": "s1", "role": "STUDENT", "parameters": {"concept": "Algebra"}}),
        ("/api/v1/parent/academic-summary", {"user_id": "p1", "role": "PARENT", "parameters": {"student_id": "s1"}}),
    ],
)
async def test_endpoint_rejects_invalid_secret(endpoint, payload):
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.post(
            endpoint,
            headers={"x-internal-secret": "forged_malicious_secret_token"},
            json=payload,
        )
        assert response.status_code == 401
        assert "Invalid or missing internal service secret" in response.json().get("detail", "")
