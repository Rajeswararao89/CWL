#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  firewall_setup.sh — UFW Firewall Configuration
#  CWL DevOps Internship Assignment | Task 5
#
#  Configures UFW to:
#  - Allow SSH only from a specific trusted IP
#  - Allow HTTP (port 80)
#  - Allow application port 8000
#  - Deny all other inbound traffic by default
# ═══════════════════════════════════════════════════════════════

set -e

# ── EDIT THIS: Set the trusted IP for SSH access ──────────────
TRUSTED_SSH_IP="10.0.2.2"  # Replace with your actual host/admin IP
# ─────────────────────────────────────────────────────────────

echo "════════════════════════════════════════════════"
echo " Configuring UFW Firewall"
echo " Trusted SSH IP: $TRUSTED_SSH_IP"
echo "════════════════════════════════════════════════"
echo ""

# ── Step 1: Install UFW (if not present) ──────────────────────
echo "[1/8] Installing UFW..."
sudo apt install -y ufw > /dev/null
echo "      ✓ UFW available."

# ── Step 2: Reset UFW to clean state ──────────────────────────
echo "[2/8] Resetting UFW to defaults..."
sudo ufw --force reset
echo "      ✓ UFW reset."

# ── Step 3: Set default policies ──────────────────────────────
echo "[3/8] Setting default policies..."
sudo ufw default deny incoming   # Block all inbound by default
sudo ufw default allow outgoing  # Allow all outbound
echo "      ✓ Default: DENY incoming, ALLOW outgoing."

# ── Step 4: Allow SSH only from trusted IP ────────────────────
echo "[4/8] Allowing SSH (port 22) from $TRUSTED_SSH_IP only..."
sudo ufw allow from "$TRUSTED_SSH_IP" to any port 22 proto tcp
echo "      ✓ SSH allowed from $TRUSTED_SSH_IP."

# ── Step 5: Allow HTTP (port 80) ──────────────────────────────
echo "[5/8] Allowing HTTP (port 80)..."
sudo ufw allow 80/tcp
echo "      ✓ HTTP (80/tcp) allowed."

# ── Step 6: Allow application port 8000 ──────────────────────
echo "[6/8] Allowing Docker app port 8000..."
sudo ufw allow 8000/tcp
echo "      ✓ Port 8000/tcp allowed."

# ── Step 7: Enable UFW ────────────────────────────────────────
echo "[7/8] Enabling UFW..."
sudo ufw --force enable
echo "      ✓ UFW enabled."

# ── Step 8: Display final rules ───────────────────────────────
echo ""
echo "[8/8] Final firewall status:"
echo ""
sudo ufw status verbose

echo ""
echo "════════════════════════════════════════════════"
echo " Firewall configuration complete!"
echo "════════════════════════════════════════════════"
