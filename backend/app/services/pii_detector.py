import re

EMAIL_PATTERN = r"[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+"
PHONE_PATTERN = r"\b\d{10}\b"


def detect_pii(value):

    if isinstance(value, str):

        if re.match(EMAIL_PATTERN, value):
            return "email"

        if re.match(PHONE_PATTERN, value):
            return "phone"

    return None