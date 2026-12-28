"""
End-to-End Live API Verification Suite for Inai Matrimony (Mock DB Mode).
Validates all Section 9 Acceptance Criteria against the running Spring Boot backend:
  1. 6-language Accept-Language localization (en, ta, te, ml, kn, hi)
  2. Registration & Dev-Mode OTP delivery (Twilio OFF)
  3. Mandatory Dual Verification Gate (403 VERIFICATION_REQUIRED until both SMS + Email verified)
  4. Multi-Religion Profile CRUD, legal min age (18F/21M), Photo upload
  5. Matches, Advanced Search, 10 Poruthams / 36-pt Ashtakoota & Non-Hindu Lifestyle Compatibility
  6. Zero-Leak Contact Privacy: Masked -> Pending -> Approved Reveal -> Revoked Re-Masked (raw JSON check)
  7. Interests & In-App Chat Independence while contacts are masked
  8. Abuse Report + Admin RBAC Isolation (ROLE_USER -> 403) + Admin Moderation + Dynamic Locale + Audit Logs
"""
import json
import sys
import time
import urllib.error
import urllib.request

BASE_URL = "http://18.118.10.21:8090"


def request(method: str, path: str, body=None, token: str = None, lang: str = "en"):
    url = f"{BASE_URL}{path}"
    data = json.dumps(body).encode("utf-8") if body is not None else None
    headers = {
        "Accept": "application/json",
        "Accept-Language": lang,
    }
    if data is not None:
        headers["Content-Type"] = "application/json"
    if token:
        headers["Authorization"] = f"Bearer {token}"

    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            raw = resp.read().decode("utf-8")
            return resp.status, raw, json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8")
        try:
            parsed = json.loads(raw) if raw else {}
        except Exception:
            parsed = {"raw": raw}
        return e.code, raw, parsed


def assert_eq(actual, expected, label):
    if actual != expected:
        raise AssertionError(f"[FAIL] {label}: expected {expected!r}, got {actual!r}")
    print(f"  [PASS] {label}")


def assert_true(cond, label):
    if not cond:
        raise AssertionError(f"[FAIL] {label}")
    print(f"  [PASS] {label}")


def main():
    ts = int(time.time()) % 100000
    print("=== INAI MATRIMONY LIVE E2E VERIFICATION (MOCK DB) ===\n")

    # 1. Multi-language Master Data (6 launch languages)
    print("1. Verifying 6-Language Localization (en, ta, te, ml, kn, hi)...")
    labels_by_lang = {}
    for lang in ["en", "ta", "te", "ml", "kn", "hi"]:
        status, _, body = request("GET", "/api/v1/master-data?category=RELIGION", lang=lang)
        assert_eq(status, 200, f"GET /master-data ({lang}) status 200")
        items = body.get("data", {}).get("items", [])
        assert_true(len(items) >= 5, f"Religions returned for {lang} ({len(items)})")
        hindu = next((i for i in items if i.get("key") == "HINDU"), None)
        assert_true(hindu is not None and bool(hindu.get("label")), f"Localized HINDU label in {lang}: {hindu.get('label') if hindu else None}")
        labels_by_lang[lang] = hindu["label"]
    assert_true(len(set(labels_by_lang.values())) >= 5, f"Distinct native script labels across launch languages: {labels_by_lang}")

    # 2. Register User A (Man) & User B (Woman) with Dev OTPs
    print("\n2. Registering User A & User B and verifying Dev-Mode OTPs...")
    a_email = f"karthik.{ts}@example.com"
    a_phone = f"98400{ts:05d}"
    status, _, reg_a = request("POST", "/api/v1/auth/register", {
        "email": a_email,
        "mobileNumber": a_phone,
        "countryCode": "+91",
        "password": "User@12345",
        "preferredLanguage": "ta",
    }, lang="ta")
    assert_eq(status, 200, "Register User A status 200")
    a_data = reg_a["data"]
    a_token = a_data["accessToken"]
    assert_eq(a_data["mobileVerified"], False, "User A mobileVerified initially false")
    assert_eq(a_data["emailVerified"], False, "User A emailVerified initially false")
    assert_true(bool(a_data.get("devMobileOtp")) and bool(a_data.get("devEmailOtp")), "Dev OTPs returned in dev mode")

    b_email = f"divya.{ts}@example.com"
    b_phone = f"98411{ts:05d}"
    status, _, reg_b = request("POST", "/api/v1/auth/register", {
        "email": b_email,
        "mobileNumber": b_phone,
        "countryCode": "+91",
        "password": "User@12345",
        "preferredLanguage": "en",
    })
    assert_eq(status, 200, "Register User B status 200")
    b_data = reg_b["data"]
    b_token = b_data["accessToken"]
    b_code = b_data["profileCode"]

    # 3. Mandatory Dual Verification Gate (403 until BOTH verified)
    print("\n3. Verifying Strict Dual-Verification Gate (403 VERIFICATION_REQUIRED)...")
    for path in ["/api/v1/profiles/me", "/api/v1/matches", "/api/v1/chat/conversations"]:
        st, _, err = request("GET", path, token=a_token)
        assert_eq(st, 403, f"Unverified User A blocked on {path} with 403")
        assert_eq(err.get("code"), "VERIFICATION_REQUIRED", f"Error code VERIFICATION_REQUIRED on {path}")

    # Verify Mobile ONLY -> must STILL be 403!
    st, _, v1 = request("POST", "/api/v1/verification/verify-otp", {"channel": "SMS", "otp": a_data["devMobileOtp"]}, token=a_token)
    assert_eq(st, 200, "User A SMS OTP verified")
    assert_eq(v1["data"]["canAccessProfiles"], False, "Half-verified user still cannot access profiles")
    st, _, err = request("GET", "/api/v1/matches", token=a_token)
    assert_eq(st, 403, "Mobile-only verified User A still blocked with 403")

    # Verify Email -> now unlocked!
    st, _, v2 = request("POST", "/api/v1/verification/verify-otp", {"channel": "EMAIL", "otp": a_data["devEmailOtp"]}, token=a_token)
    assert_eq(st, 200, "User A Email OTP verified")
    assert_eq(v2["data"]["canAccessProfiles"], True, "Dual-verified User A unlocked")

    # Dual verify User B
    request("POST", "/api/v1/verification/verify-otp", {"channel": "MOBILE", "otp": b_data["devMobileOtp"]}, token=b_token)
    st, _, vb = request("POST", "/api/v1/verification/verify-otp", {"channel": "EMAIL", "otp": b_data["devEmailOtp"]}, token=b_token)
    assert_eq(vb["data"]["canAccessProfiles"], True, "Dual-verified User B unlocked")

    # 4. Profile Creation, Legal Min Age Check & Photo Upload
    print("\n4. Testing Profile Creation, Legal Age Validation & Photo Upload...")
    st, _, _ = request("PUT", "/api/v1/profiles/me", {
        "profileCreatedBy": "SELF",
        "fullName": "Underage Test",
        "gender": "MALE",
        "dateOfBirth": "2008-05-10",
        "maritalStatus": "NEVER_MARRIED",
        "motherTongue": "ta",
        "religion": "HINDU",
    }, token=a_token)
    assert_eq(st, 400, "Male under 21 rejected with 400")

    st, _, _ = request("PUT", "/api/v1/profiles/me", {
        "profileCreatedBy": "SELF",
        "fullName": "Karthik Sundaram",
        "gender": "MALE",
        "dateOfBirth": "1996-04-12",
        "maritalStatus": "NEVER_MARRIED",
        "motherTongue": "ta",
        "religion": "HINDU",
        "community": "Iyer",
        "religionDetails": {
            "gothram": "Bharadwaja",
            "rasi": "VRISHABHA",
            "nakshatra": "ROHINI",
            "dosham": "NO",
        },
        "education": "B.Tech",
        "occupation": "Senior Software Engineer",
        "annualIncomeInr": 3000000,
        "heightCm": 176,
        "diet": "VEGETARIAN",
        "city": "Chennai",
        "state": "Tamil Nadu",
        "country": "India",
        "bio": "Traditional values with modern outlook.",
    }, token=a_token)
    assert_eq(st, 200, "User A profile saved")

    st, _, _ = request("PUT", "/api/v1/profiles/me", {
        "profileCreatedBy": "DAUGHTER",
        "fullName": "Divya Natarajan",
        "gender": "FEMALE",
        "dateOfBirth": "1998-08-22",
        "maritalStatus": "NEVER_MARRIED",
        "motherTongue": "ta",
        "religion": "HINDU",
        "community": "Iyer",
        "religionDetails": {
            "gothram": "Kasyapa",
            "rasi": "KARKATAKA",
            "nakshatra": "PUSHYA",
            "dosham": "NO",
        },
        "education": "M.S. Data Science",
        "occupation": "Lead Analyst",
        "annualIncomeInr": 2500000,
        "heightCm": 163,
        "diet": "VEGETARIAN",
        "city": "Bengaluru",
        "state": "Karnataka",
        "country": "India",
        "bio": "Family-oriented professional seeking compatible alliance.",
    }, token=b_token)
    assert_eq(st, 200, "User B profile saved")

    st, _, photo_res = request("POST", "/api/v1/profiles/me/photos", {
        "url": "https://placehold.co/600x750/8B0E3A/FFFFFF?text=Divya",
        "caption": "Primary portrait",
        "primary": True,
    }, token=b_token)
    assert_eq(st, 200, "User B photo uploaded (PENDING moderation)")
    photo_id = photo_res["data"]["id"]

    # 5. Discovery, Search & Compatibility (Porutham + Ashtakoota + Non-Hindu)
    print("\n5. Testing Matches, Search & Compatibility Engines...")
    st, _, matches = request("GET", "/api/v1/matches?tab=all", token=a_token)
    assert_eq(st, 200, "GET /matches status 200")
    assert_true(len(matches["data"]) >= 1, f"Found {len(matches['data'])} matches for User A")

    st, _, search_res = request("POST", "/api/v1/search", {"query": b_code}, token=a_token)
    assert_eq(st, 200, "POST /search by Profile ID status 200")
    assert_true(any(p["profileCode"] == b_code for p in search_res["data"]), "Search found User B by Profile ID")

    st, _, porutham = request("POST", "/api/v1/compatibility/porutham", {"targetProfileCode": b_code}, token=a_token)
    assert_eq(st, 200, "Hindu 10 Poruthams + 36-pt Ashtakoota calculated")
    assert_eq(porutham["data"]["mode"], "HINDU_HOROSCOPE", "Hindu mode is HINDU_HOROSCOPE")
    assert_eq(porutham["data"]["poruthamTotal"], 10, "10 Poruthams total is 10")
    assert_eq(porutham["data"]["ashtakootaMax"], 36.0, "Ashtakoota maxScore is 36.0")

    st, _, non_hindu = request("POST", "/api/v1/compatibility/porutham", {"targetProfileCode": "IM10005"}, token=a_token)
    assert_eq(st, 200, "Non-Hindu Cultural & Lifestyle compatibility calculated")
    assert_eq(non_hindu["data"]["mode"], "CULTURAL_LIFESTYLE", "Non-Hindu returns CULTURAL_LIFESTYLE mode")

    # 6. Zero-Leak Contact Privacy Lifecycle
    print("\n6. Verifying Zero-Leak Contact Privacy (Masked -> Pending -> Approved -> Revoked)...")
    st, raw_before, detail_before = request("GET", f"/api/v1/profiles/{b_code}", token=a_token)
    assert_eq(st, 200, "User A fetches User B profile")
    assert_eq(detail_before["data"]["contactVisible"], False, "Before request: contactVisible is false")
    assert_eq(detail_before["data"]["contactRequestStatus"], "NONE", "Before request: status is NONE")
    assert_true(b_phone not in raw_before and b_email not in raw_before, "ZERO-LEAK: real phone & email absent from raw JSON before approval")

    st, _, req_res = request("POST", f"/api/v1/contact-requests/{b_code}", {"note": "Our families would like to connect."}, token=a_token)
    assert_eq(st, 200, "User A requests contact details")
    req_id = req_res["data"]["id"]

    st, raw_pending, detail_pending = request("GET", f"/api/v1/profiles/{b_code}", token=a_token)
    assert_eq(detail_pending["data"]["contactRequestStatus"], "PENDING", "After request: status is PENDING")
    assert_true(b_phone not in raw_pending and b_email not in raw_pending, "ZERO-LEAK: real phone & email absent while PENDING")

    st, _, approve_res = request("PATCH", f"/api/v1/contact-requests/{req_id}", {"action": "APPROVE"}, token=b_token)
    assert_eq(st, 200, "User B approves contact share")

    st, _, detail_approved = request("GET", f"/api/v1/profiles/{b_code}", token=a_token)
    assert_eq(detail_approved["data"]["contactVisible"], True, "After approval: contactVisible is true")
    assert_eq(detail_approved["data"]["phoneNumber"], b_phone, "After approval: real phone revealed")
    assert_eq(detail_approved["data"]["email"], b_email, "After approval: real email revealed")

    st, _, _ = request("PATCH", f"/api/v1/contact-requests/{req_id}", {"action": "REVOKE"}, token=b_token)
    assert_eq(st, 200, "User B revokes contact share")

    st, raw_revoked, detail_revoked = request("GET", f"/api/v1/profiles/{b_code}", token=a_token)
    assert_eq(detail_revoked["data"]["contactVisible"], False, "After revoke: contactVisible reverted to false")
    assert_eq(detail_revoked["data"]["contactRequestStatus"], "REVOKED", "After revoke: status is REVOKED")
    assert_true(b_phone not in raw_revoked and b_email not in raw_revoked, "ZERO-LEAK: real phone & email completely absent from raw JSON after revoke")

    # 7. Interests & In-App Chat Independence
    print("\n7. Verifying Interests & In-App Chat Independence (with contacts masked)...")
    st, _, interest = request("POST", f"/api/v1/interests/{b_code}", {"message": "Namaste! Would love to connect our families."}, token=a_token)
    assert_eq(st, 200, "User A sent alliance interest")
    interest_id = interest["data"]["id"]

    st, _, _ = request("PATCH", f"/api/v1/interests/{interest_id}", {"action": "ACCEPT"}, token=b_token)
    assert_eq(st, 200, "User B accepted alliance interest")

    st, _, conv = request("POST", f"/api/v1/chat/conversations/{b_code}", token=a_token)
    assert_eq(st, 200, "Opened 1-on-1 conversation")
    conv_id = conv["data"]["id"]

    st, _, _ = request("POST", f"/api/v1/chat/conversations/{conv_id}/messages", {"content": "Vanakkam! Glad to connect here safely."}, token=a_token)
    assert_eq(st, 200, "User A sent in-app chat message while contacts remain masked")

    st, _, msgs = request("GET", f"/api/v1/chat/conversations/{conv_id}/messages", token=b_token)
    assert_eq(st, 200, "User B fetched conversation messages")
    assert_true(any("Vanakkam" in m["content"] for m in msgs["data"]), "User B received User A's chat message")

    # 8. Admin RBAC Isolation, Moderation & Audit Logs
    print("\n8. Verifying Admin Web RBAC Isolation, Moderation & Audit Logs...")
    st, _, _ = request("GET", "/api/v1/admin/dashboard/metrics", token=a_token)
    assert_eq(st, 403, "ROLE_USER JWT rejected with 403 Forbidden on /api/v1/admin/**")

    st, _, rep = request("POST", "/api/v1/reports", {
        "targetType": "PROFILE",
        "targetProfileCode": "IM10008",
        "reason": "FAKE_PROFILE",
        "description": "E2E test safety report",
    }, token=a_token)
    assert_eq(st, 200, "User A submitted abuse report")
    report_id = rep["data"]["id"]

    st, _, admin_login = request("POST", "/api/v1/admin/auth/login", {
        "email": "admin@inaimatrimony.com",
        "password": "Admin@12345",
    })
    assert_eq(st, 200, "Super Admin login succeeded")
    admin_token = admin_login["data"]["accessToken"]

    st, _, metrics = request("GET", "/api/v1/admin/dashboard/metrics", token=admin_token)
    assert_eq(st, 200, "Admin fetched executive KPI metrics")
    assert_true(metrics["data"]["totalUsers"] >= 10, f"Metrics totalUsers={metrics['data']['totalUsers']}")

    st, _, _ = request("PATCH", f"/api/v1/admin/moderation/photos/{photo_id}", {"action": "APPROVE"}, token=admin_token)
    assert_eq(st, 200, "Admin approved User B's pending photo")

    st, _, _ = request("PATCH", f"/api/v1/admin/reports/{report_id}", {
        "status": "ACTIONED",
        "resolutionNote": "Reviewed during E2E test and resolved.",
    }, token=admin_token)
    assert_eq(st, 200, "Admin resolved abuse report")

    st, _, md = request("POST", "/api/v1/admin/master-data", {
        "category": "SUPPORTED_LANGUAGE",
        "key": f"mr_{ts}",
        "labels": {"en": "Marathi", "ta": "மராத்தி", "te": "మరాఠీ", "ml": "മറാത്തി", "kn": "ಮರಾಠಿ", "hi": "मराठी", "mr": "मराठी"},
        "sortOrder": 7,
        "active": True,
    }, token=admin_token)
    assert_eq(st, 200, "Admin dynamically added Marathi locale via master-data")

    st, _, logs = request("GET", "/api/v1/admin/audit-logs", token=admin_token)
    assert_eq(st, 200, "Admin fetched immutable audit logs")
    assert_true(len(logs["data"]) >= 4, f"Audit logs captured {len(logs['data'])} admin events")

    print("\n============================================================")
    print("ALL LIVE END-TO-END ACCEPTANCE CRITERIA PASSED SUCCESSFULLY!")
    print("============================================================")


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print(f"\nE2E TEST FAILED: {exc}", file=sys.stderr)
        sys.exit(1)
