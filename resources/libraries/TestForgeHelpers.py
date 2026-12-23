"""Small helper keywords for the TestForge suite (text parsing only; no browser access)."""
import re


def release_status(text):
    """Return the release status chip (Not ready, At risk or Ready) shown next to "Release <version>"."""
    match = re.search(r"Release\s+\S+\s+(Not ready|At risk|Ready)\b", text)
    return match.group(1) if match else ""


def first_integer(pattern, text):
    """Return the first capture group of pattern in text as an int. Fails with a clear message if absent."""
    match = re.search(pattern, text)
    if not match:
        raise AssertionError(f"Pattern {pattern!r} was not found in the page text.")
    return int(match.group(1).replace(",", ""))


def option_labels(options):
    """Turn Browser's Get Select Options result into a plain list of labels."""
    return [option["label"] for option in options]
