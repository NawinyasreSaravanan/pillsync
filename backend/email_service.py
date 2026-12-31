"""Optional SMTP email delivery helper for PillSync automated alerts.

Uses only Python's standard library (smtplib + email.message).
Configure in `.env`:
  SMTP_HOST=smtp.gmail.com
  SMTP_PORT=587
  SMTP_USER=you@example.com
  SMTP_PASSWORD=your-app-password
  SMTP_FROM=PillSync Alerts <you@example.com>
  SMTP_USE_TLS=true

When SMTP_HOST / SMTP_USER / SMTP_PASSWORD are not set, calls safely return
False so local development and automated tests continue without errors.
"""

from email.message import EmailMessage
import os
import smtplib
import ssl


def is_smtp_configured() -> bool:
    return bool(
        os.environ.get("SMTP_HOST", "").strip()
        and os.environ.get("SMTP_USER", "").strip()
        and os.environ.get("SMTP_PASSWORD", "").strip()
    )


def send_alert_email(to_email: str, subject: str, body: str) -> bool:
    """Send an alert email via SMTP if configured; returns True on success."""
    recipient = (to_email or "").strip()
    if not recipient or not is_smtp_configured():
        return False

    host = os.environ["SMTP_HOST"].strip()
    port = int(os.environ.get("SMTP_PORT", "587"))
    username = os.environ["SMTP_USER"].strip()
    password = os.environ["SMTP_PASSWORD"].strip()
    sender = os.environ.get("SMTP_FROM", username).strip() or username
    use_tls = os.environ.get("SMTP_USE_TLS", "true").strip().lower() not in ("0", "false", "no")

    msg = EmailMessage()
    msg["From"] = sender
    msg["To"] = recipient
    msg["Subject"] = f"[PillSync] {subject}"
    msg.set_content(body)

    try:
        if port == 465:
            context = ssl.create_default_context()
            with smtplib.SMTP_SSL(host, port, context=context, timeout=10) as server:
                server.login(username, password)
                server.send_message(msg)
        else:
            with smtplib.SMTP(host, port, timeout=10) as server:
                if use_tls:
                    context = ssl.create_default_context()
                    server.starttls(context=context)
                server.login(username, password)
                server.send_message(msg)
        return True
    except Exception as exc:
        print(f"[PillSync-SMTP] Email delivery failed to {recipient}: {exc}")
        return False
