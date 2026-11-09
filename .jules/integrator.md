## 2026-09-23 - Integrator: fix paru awk parsing drift
**Learning:** `paru` and `pacman` multi-line dependency outputs use strict formatting with colons (e.g., `Optional Deps :`). Parsing this with loose alphabetic regex like `/^[a-zA-Z]/` causes parsing drift and early truncation when multi-line entries wrap.
**Action:** When parsing sections headers in pacman/paru stdout (like `Depends On :`), use stricter format-matching regex like `/^[A-Z][a-zA-Z -]*[[:space:]]*:/` to robustly detect headers and ignore wrapped dependency lines. When patching external tools, ensure `jules_setup.sh` patch blocks are placed *inside* the generic `for` loop so they actually trigger.
## 2026-09-24 - Integrator: fix paru awk parsing drift
**Learning:** Parsing `paru` and `pacman` outputs for dependencies requires a strict regex for section headers (`/^[A-Z][a-zA-Z -]*[[:space:]]*:/`) to prevent bugs when parsing multi-line outputs like `Optional Deps :`.
**Action:** Apply strict format matching for headers when using awk for output processing.
