#!/bin/bash
# Builds /etc/odoo/odoo.runtime.conf (git-ignored) from etc/odoo.conf + the
# master password given in .env, so the password is never stored in git.
set -e
SRC=/etc/odoo/odoo.conf
DST="${ODOO_RC:-/etc/odoo/odoo.runtime.conf}"
if [ -z "$ODOO_MASTER_PASSWORD" ]; then
    echo "ODOO_MASTER_PASSWORD is not set (see .env.example)" >&2
    exit 1
fi
grep -v -E '^\s*admin_passwd\s*=' "$SRC" > "$DST"
printf '\nadmin_passwd = %s\n' "$ODOO_MASTER_PASSWORD" >> "$DST"
chmod 600 "$DST"
exec /entrypoint.sh "$@"
