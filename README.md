# termux-bot — تشغيل بوت تليجرام على تليفون أندرويد

سكربت واحد يجهّز Termux ويحط بوت تجريبي (echo bot) جاهز.

## الأمر الواحد

```
curl -fsSL https://raw.githubusercontent.com/damar1rm1-afk/termux-bot/main/bootstrap.sh | bash
```

لو `curl` مش موجود:

```
pkg install -y curl && curl -fsSL https://raw.githubusercontent.com/damar1rm1-afk/termux-bot/main/bootstrap.sh | bash
```

## بعده

```
bash ~/bots/set-token.sh
bash ~/bots/start-bot.sh
```

تشوف اللوج:

```
tail -f ~/bots/bot.log
```

توقف البوت:

```
bash ~/bots/stop-bot.sh
```

## إبقاء البوت حي

- `termux-wake-lock` (السكربت بينفّذه لوحده، وبيتكرر مع كل تشغيل).
- إيقاف تحسين البطارية لـTermux و Termux:Boot من إعدادات أندرويد.
- Termux:Boot + سكربت في `~/.termux/boot/start-bot` (السكربت بينشئه).
- أندرويد 14 أو أحدث: فعّل Developer options ثم «Disable child process restrictions».
- أندرويد 12/13: الحل محتاج ADB من كمبيوتر.

## معرفة نسخة أندرويد

```
getprop ro.build.version.release; getprop ro.build.version.sdk
```
