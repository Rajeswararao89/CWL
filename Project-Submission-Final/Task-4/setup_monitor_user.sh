#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  setup_monitor_user.sh — Secure Monitoring User Setup
#  CWL DevOps Internship Assignment | Task 4
#
#  Creates a dedicated 'monitor' user with restricted access
#  to /opt/container-monitor and no access for other users.
#
#  Usage: sudo bash setup_monitor_user.sh
# ═══════════════════════════════════════════════════════════════

set -e  # Exit immediately on error

# ── Ensure script is run as root ──────────────────────────────
if [ "$(id -u)" -ne 0 ]; then
    echo "✗ This script must be run as root: sudo bash setup_monitor_user.sh"
    exit 1
fi

MONITOR_USER="monitor"
MONITOR_DIR="/opt/container-monitor"

echo "════════════════════════════════════════════════"
echo " Setting up dedicated monitoring user & access"
echo "════════════════════════════════════════════════"
echo ""

# ── Step 1: Create dedicated user (no login shell, no home dir) ──
echo "[1/6] Creating user '$MONITOR_USER'..."
if id "$MONITOR_USER" &>/dev/null; then
    echo "      User '$MONITOR_USER' already exists. Skipping."
else
    useradd \
        --system \
        --no-create-home \
        --shell /sbin/nologin \
        --comment "Container Monitoring Service Account" \
        "$MONITOR_USER"
    echo "      ✓ User '$MONITOR_USER' created."
fi

# ── Step 2: Create monitoring directory ───────────────────────
echo "[2/6] Creating monitoring directory at $MONITOR_DIR..."
mkdir -p "$MONITOR_DIR/logs"
echo "      ✓ Directory created."

# ── Step 3: Assign ownership to monitor user ──────────────────
echo "[3/6] Assigning ownership to '$MONITOR_USER'..."
chown -R "$MONITOR_USER":"$MONITOR_USER" "$MONITOR_DIR"
echo "      ✓ Ownership assigned."

# ── Step 4: Set permissions ────────────────────────────────────
# monitor user: full access (rwx)
# group:        no access
# others:       no access
echo "[4/6] Setting permissions (700 — owner full, others none)..."
chmod 700 "$MONITOR_DIR"
chmod 700 "$MONITOR_DIR/logs"
echo "      ✓ Permissions set to 700."

# ── Step 5: Copy monitoring script and set correct ownership ──
echo "[5/6] Installing monitor.sh into $MONITOR_DIR..."
if [ -f "monitor.sh" ]; then
    cp monitor.sh "$MONITOR_DIR/monitor.sh"
    chown "$MONITOR_USER":"$MONITOR_USER" "$MONITOR_DIR/monitor.sh"
    chmod 700 "$MONITOR_DIR/monitor.sh"
    echo "      ✓ monitor.sh installed."
else
    echo "      ⚠ monitor.sh not found in current directory. Copy it manually."
fi

# ── Step 6: Allow monitor user to run docker without sudo ─────
echo "[6/6] Adding '$MONITOR_USER' to docker group..."
usermod -aG docker "$MONITOR_USER"
echo "      ✓ Added to docker group."

echo ""
echo "════════════════════════════════════════════════"
echo " Setup complete. Verifying access control..."
echo "════════════════════════════════════════════════"
echo ""

# ── Verification ──────────────────────────────────────────────
echo "Directory ownership:"
ls -ld "$MONITOR_DIR"
echo ""
echo "Directory contents:"
ls -la "$MONITOR_DIR"
echo ""
echo "User info:"
id "$MONITOR_USER"
echo ""
echo "Groups:"
groups "$MONITOR_USER"