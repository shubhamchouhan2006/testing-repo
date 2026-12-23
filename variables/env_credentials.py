"""Local-run helper: turns TESTFORGE_USERNAME / TESTFORGE_PASSWORD into Robot variables.

Use with:  robot --variablefile variables/env_credentials.py suites
On TestForge this file is not needed: the environment supplies testforge_username (Plain)
and testforge_password (Secret). Nothing here is written to disk or printed.
"""
import os


def get_variables():
    values = {}
    if os.environ.get("TESTFORGE_USERNAME"):
        values["testforge_username"] = os.environ["TESTFORGE_USERNAME"]
    if os.environ.get("TESTFORGE_PASSWORD"):
        values["testforge_password"] = os.environ["TESTFORGE_PASSWORD"]
    if os.environ.get("TESTFORGE_URL"):
        values["BASE_URL"] = os.environ["TESTFORGE_URL"].rstrip("/")
    return values
