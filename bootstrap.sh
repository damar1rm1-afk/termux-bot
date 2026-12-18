#!/data/data/com.termux/files/usr/bin/bash
# تجهيز بوت تليجرام على Termux — DAMAR
set -e

echo "== 1/6 تحديث الحزم =="
yes | pkg update -y >/dev/null 2>&1 || true
pkg install -y python >/dev/null

echo "== 2/6 تثبيت مكتبة python-telegram-bot =="
pip install --upgrade pip >/dev/null 2>&1 || true
pip install "python-telegram-bot>=21,<22"

echo "== 3/6 إنشاء مجلد البوتات =="
mkdir -p "$HOME/bots"
cd "$HOME/bots"

cat > bot.py <<'PYEOF'
import datetime
import logging
import os
import sys

from telegram import Update
from telegram.ext import (
    Application,
    CommandHandler,
    ContextTypes,
    MessageHandler,
    filters,
)

TOKEN_FILE = os.path.expanduser("~/bots/token")


def read_token():
    if not os.path.exists(TOKEN_FILE):
        sys.exit("مفيش توكن. شغّل الأول: bash ~/bots/set-token.sh")
    with open(TOKEN_FILE, "r", encoding="utf-8") as f:
        token = f.read().strip()
    if ":" not in token or len(token) < 20:
        sys.exit("التوكن شكله غلط. جرّب تاني: bash ~/bots/set-token.sh")
    return token


logging.basicConfig(
    format="%(asctime)s %(levelname)s %(message)s",
    level=logging.INFO,
)


async def cmd_start(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text(
        "أهلاً 👋 أنا بوت دمار التجريبي. ابعت أي رسالة وأنا أردّها عليك."
    )


async def echo(update: Update, context: ContextTypes.DEFAULT_TYPE):
    await update.message.reply_text(update.message.text)


def main():
    app = Application.builder().token(read_token()).build()
    app.add_handler(CommandHandler("start", cmd_start))
    app.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, echo))
    print(datetime.datetime.now().isoformat(timespec="seconds"), "bot starting", flush=True)
    app.run_polling(allowed_updates=Update.ALL_TYPES)


if __name__ == "__main__":
    main()
PYEOF

cat > set-token.sh <<'SHEOF'
#!/data/data/com.termux/files/usr/bin/bash
set -e
echo "الصق توكن البوت من BotFather وبعدين Enter (مش هيظهر على الشاشة):"
read -rs TOKEN
echo
if [ -z "$TOKEN" ]; then
  echo "مفيش توكن، مفيش تغيير."
  exit 1
fi
umask 077
printf '%s\n' "$TOKEN" > "$HOME/bots/token"
chmod 600 "$HOME/bots/token"
echo "اتحفظ في ~/bots/token (مش هيظهر في الشات ولا في اللوج)."
SHEOF

cat > start-bot.sh <<'SHEOF'
#!/data/data/com.termux/files/usr/bin/bash
cd "$HOME/bots" || exit 1
PIDFILE="$HOME/bots/bot.pid"
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
  echo "البوت شغال بالفعل (pid $(cat "$PIDFILE"))."
  exit 0
fi
termux-wake-lock 2>/dev/null || true
nohup python bot.py >> "$HOME/bots/bot.log" 2>&1 &
echo $! > "$PIDFILE"
sleep 3
echo "شغّلته. آخر سطور اللوج:"
tail -n 5 "$HOME/bots/bot.log" 2>/dev/null || true
SHEOF

cat > stop-bot.sh <<'SHEOF'
#!/data/data/com.termux/files/usr/bin/bash
PIDFILE="$HOME/bots/bot.pid"
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
  kill "$(cat "$PIDFILE")" 2>/dev/null || true
  rm -f "$PIDFILE"
  echo "وقّفت البوت."
else
  echo "البوت مش شغال أصلًا."
fi
SHEOF

chmod +x set-token.sh start-bot.sh stop-bot.sh

echo "== 4/6 wake lock =="
termux-wake-lock 2>/dev/null || true

echo "== 5/6 تشغيل تلقائي بعد إعادة تشغيل التليفون =="
mkdir -p "$HOME/.termux/boot"
cat > "$HOME/.termux/boot/start-bot" <<'SHEOF'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
sleep 20
bash "$HOME/bots/start-bot.sh"
SHEOF
chmod +x "$HOME/.termux/boot/start-bot"

echo "== 6/6 خلصنا =="
echo "الخطوة الجاية:"
echo "  bash ~/bots/set-token.sh"
echo "  bash ~/bots/start-bot.sh"
