# Choutes Project: before the first desktop of a new account starts, the look chosen in Plasma
# Setup (dark or light, and the accent colour; see /usr/lib/choutesos/first-appearance).
if [ -x /usr/lib/choutesos/first-appearance ]; then
    /usr/lib/choutesos/first-appearance >/dev/null 2>&1 || true
fi
