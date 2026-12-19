#!/usr/bin/env python3
import os
import re
import sys


def shell_quote_single(value):
    return "'" + value.replace("'", "'\\''") + "'"


def check(name, value, reject_trailing_backslash=False):
    for ch in value:
        if not (0x20 <= ord(ch) <= 0x7e):
            sys.exit(f"Error: {name} contains non-printable or non-ASCII characters; not baking credentials")
    if reject_trailing_backslash and value.endswith("\\"):
        sys.exit(f"Error: {name} ends with a backslash, which would corrupt the preseed line continuation; not baking credentials")


def main():
    path = sys.argv[1]
    root_pass = os.environ.get("ROOT_PASS", "")
    pc_pass = os.environ.get("PC_PASS", "")
    nas_user = os.environ.get("NAS_USER", "")
    nas_pass = os.environ.get("NAS_PASS", "")

    with open(path) as f:
        content = f.read()

    check("root password", root_pass, True)
    check("pc password", pc_pass, True)
    check("NAS username", nas_user)
    check("NAS password", nas_pass)

    content = re.sub(r"(d-i passwd/root-password password ).*", lambda m: m.group(1) + root_pass, content)
    content = re.sub(r"(d-i passwd/root-password-again password ).*", lambda m: m.group(1) + root_pass, content)
    content = re.sub(r"(d-i passwd/user-password password ).*", lambda m: m.group(1) + pc_pass, content)
    content = re.sub(r"(d-i passwd/user-password-again password ).*", lambda m: m.group(1) + pc_pass, content)

    if nas_user and nas_pass:
        creds = (
            "printf 'username=%s\\npassword=%s\\n' "
            + shell_quote_single(nas_user) + " " + shell_quote_single(nas_pass)
            + " > /target/home/pc/.smbcredentials-nas2; "
            + "chown pc:pc /target/home/pc/.smbcredentials-nas2; "
            + "chmod 600 /target/home/pc/.smbcredentials-nas2; "
        )
        content = content.replace("@@NAS_CREDS@@", creds)
    else:
        content = "\n".join(line for line in content.split("\n") if "@@NAS_CREDS@@" not in line)

    with open(path, "w") as f:
        f.write(content)


if __name__ == "__main__":
    main()
