<p align="center">
  <img src="assets/icon.svg" width="128" height="128" alt="لوگوی Emberfall" />
</p>

<h1 align="center">Emberfall — امبرفال</h1>

<p align="center">
  <strong>یک بازی مترویدوانیای دوبعدی مینیمال با کنترل‌های دقیق در قلعه خاکستر (Citadel of Ash)</strong><br />
  ساخته‌شده با <strong>Godot 4.8</strong> (GDScript با تایپینگ سخت‌گیرانه) برای <strong>ویندوز</strong> و <strong>اندروید</strong> از یک کدبیس مشترک.
</p>

<p align="center">
  <a href="README.md"><strong>English README</strong></a> ·
  <a href="#ویژگی‌ها">ویژگی‌ها</a> ·
  <a href="#کنترل‌ها">کنترل‌ها</a> ·
  <a href="#نحوه-اجرا-و-نصب">نحوه اجرا</a> ·
  <a href="#خروجی-گرفتن-از-سورس">ساخت خروجی</a>
</p>

---

## معرفی

**Emberfall** یک بازی اکشن-پلتفرمر دوبعدی با الهام از *Hollow Knight* و پالت رنگی تاریک (**ذغالی، خاکستری خاکستر، مشکی عمیق و نارنجی اخگر**) است. در ۴ اتاق به‌هم‌پیوسته قلعه کاوش کنید، قابلیت‌های جدید آزاد کنید، دیوارهای ترک‌خورده و میان‌برها را باز کنید و با باس **The Cinder Warden** مبارزه کنید.

## ویژگی‌ها

- **حرکت دقیق و روان:** پرش متغیر (Short Hop / Full Jump)، Coyote Time، Jump Buffering، چرخش سریع، سر خوردن روی دیوار (Wall Slide)، پرش از دیوار (Wall Jump) و Dash افقی بدون جاذبه با فریم‌های بی‌آسیبی (i-frames) و رد نورانی نارنجی.
- **مبارزه ۴ جهته و Pogo:** حمله هم‌زمان با دویدن و پرش (`چپ`، `راست`، `بالا` و در هوا `پایین`)، **Pogo Attack** با ریست شدن Air Dash و Double Jump، Hitstop، لرزش دوربین، جرقه برخورد و پس‌زدن افقی.
- **سیستم جان، Ember و سیو خودکار:** ۵ جان اولیه (قابل ارتقا با آیتم مخفی)، نوار انرژی **Ember** با ضربه زدن به دشمنان، قابلیت **Heal** با نگه‌داشتن دکمه، و چک‌پوینت‌های **Ash Brazier** با ذخیره‌سازی خودکار JSON در مسیر `user://emberfall_save.json`.
- **قابلیت‌های قابل آزادسازی:**
  - **Ember Blast:** جادوی دوربرد نافذ برای آسیب سنگین و شکستن دیوارهای ترک‌خورده (`CrackedWall`)
  - **Cinder Wings:** پرش دوتایی (Double Jump) در هوا با ریست روی زمین، دیوار یا Pogo
- **نقشه ۴ اتاقی به‌هم‌پیوسته و مپ Fog-of-War:**
  - `Citadel Courtyard` (هاپ مرکزی و مشعل شروع)
  - `Ash Crypts` (مسیر چالش‌برانگیز مبارزه و پلتفرمینگ، مهر Ember Seal، اهرم میان‌بر و اتاق مخفی ارتقای Max HP)
  - `Ashen Spire` (برج عمودی شامل دو Shrine آزادسازی قابلیت‌ها و دیوار ترک‌خورده)
  - `Warden's Gate` (آرنای باس‌فایت با دروازه قفل‌شونده، چک‌پوینت قبل از باس و دکمه `Rematch`)
- **دشمنان و باس چندفازی:**
  - **Ash Walker** (دشمن زمینی با گشت‌زنی، تشخیص لبه و دیوار، هشدار نارنجی و حمله جهشی)
  - **Cinder Wisp** (دشمن پرنده با حرکت سینوسی و تعقیب بازیکن)
  - **The Cinder Warden** (باس با ۳ الگوی حمله مشخص: *Dash Slash*، *Leap Slam* با موج زمینی و *Ember Pillars*، به‌همراه فاز ۲ سریع‌تر در ۵۰٪ جان)
- **صدا، منوها و کنترل لمسی اندروید:**
  - **AudioManager** با ۱۳ افکت صوتی تولیدشده به‌صورت رویه‌ای (`AudioStreamWAV`) و دکمه بی‌صدا کردن
  - انتقال نرم بین صحنه‌ها (`SceneTransition`)، منوی اصلی (`CONTINUE` / `NEW GAME` / `BOSS RUSH` / `TEST ARENA`) و منوی مکث (`PauseMenu`)
  - کنترل‌های لمسی **Android `TouchScreenButton`** (D-Pad چهارجهته، دکمه‌های اکشن + نمایش خودکار دکمه `Cast` بعد از آزاد شدن، دکمه `MAP` و `PAUSE`)

```text
                      ┌──────────────────┐
                      │   ASHEN SPIRE    │
                      │  (Ember Blast و  │
                      │  Cinder Wings)   │
                      └────────┬─────────┘
                               │
  ┌──────────────────┐  ┌──────┴───────────┐  ┌──────────────────┐
  │   ASH CRYPTS     ├──┤CITADEL COURTYARD ├──┤  WARDEN'S GATE   │
  │ (مهر، میان‌بر و  │  │   (هاپ و مشعل)   │  │ (Cinder Warden)  │
  │  جان مخفی +۱)    │  └──────────────────┘  └──────────────────┘
  └──────────────────┘
```

## کنترل‌ها

| عملکرد | کیبورد | دسته بازی (Gamepad) | لمسی (Android) |
| :--- | :--- | :--- | :--- |
| **حرکت چپ / راست** | `A` / `D` یا `←` / `→` | D-Pad / استیک چپ | D-Pad پایین-چپ |
| **نگاه به بالا** *(ضربه بالا / استراحت)* | `W` یا `↑` | D-Pad بالا | بالا در D-Pad چپ |
| **نگاه به پایین** *(Pogo در هوا)* | `S` یا `↓` | D-Pad پایین | پایین در D-Pad چپ |
| **پرش / پرش دوتایی** | `Space` یا `Z` | `A` / `Cross` | دکمه `Jump` |
| **دش (Dash)** | `Shift` | `RT` / `R2` | دکمه `Dash` |
| **ضربه / Pogo** | `J` یا `X` | `X` / `Square` | دکمه `Attack` |
| **Ember Blast (جادو)** *(پس از آزادسازی)* | `F` یا `C` | `RB` / `R1` یا `Y` / `Triangle` | دکمه `Cast` *(پس از آزادسازی نمایان می‌شود)* |
| **هیل (Heal)** *(۳۳ Ember، روی زمین)* | `K` | `B` / `Circle` | دکمه `Heal` |
| **نقشه (Map)** | `Tab` یا `M` | `Back` / `Select` | دکمه `MAP` (بالا-راست) |
| **مکث (Pause)** | `Esc` | `Start` / `Options` | دکمه `Pause` (بالا-راست) |

## نحوه اجرا و نصب

### روش ۱ — اجرا از طریق Godot 4.8 *(پیشنهادی برای تست و توسعه)*
1. **[Godot Engine 4.8](https://godotengine.org/download/)** (نسخه Standard) را دانلود کنید.
2. مخزن را کلون کنید:
   ```bash
   git clone https://github.com/Tahagho82/Emberfall.git
   ```
3. در Godot روی **Import** بزنید و فایل `Emberfall/project.godot` را انتخاب کنید.
4. کلید **`F5`** (یا دکمه Play) را بزنید تا بازی از منوی اصلی اجرا شود.

### روش ۲ — فایل نصب آماده *(Windows `.exe` / Android `.apk`)*
پس از آپلود بیلدهای نهایی، از بخش **[Releases](https://github.com/Tahagho82/Emberfall/releases)** همین مخزن دانلود کنید.

## خروجی گرفتن از سورس

تنظیمات اکسپورت (`export_presets.cfg`) و اسکریپت‌های آماده PowerShell در پروژه قرار دارند:

```powershell
# اختیاری: اگر godot در PATH نیست مسیر نسخه console را مشخص کنید
$env:GODOT_BIN = "C:\Path\To\Godot_v4.8-stable_win64_console.exe"

# خروجی ویندوز -> builds/windows/Emberfall.exe
.\scripts\build_windows.ps1

# خروجی اندروید -> builds/android/Emberfall.apk
.\scripts\build_android.ps1
```

برای پیش‌نیازهای دستی (Export Templates، OpenJDK 17، Android SDK و Keystore) فایل **[EXPORT_GUIDE.md](EXPORT_GUIDE.md)** را ببینید.

## ساختار پروژه و مستندات

- **[RULES.md](RULES.md)** — قوانین کدنویسی، تایپینگ سخت‌گیرانه، FSM و لایه‌های برخورد
- **[PLAN.md](PLAN.md)** — نقشه راه توسعه بازی
- **[ART_ASSET_SPEC.md](ART_ASSET_SPEC.md)** — راهنمای جایگزین کردن اسپرایت‌های نهایی (پیکسل‌آرت یا دستی)
- **[EXPORT_GUIDE.md](EXPORT_GUIDE.md)** — چک‌لیست خروجی ویندوز و اندروید

## مجوز استفاده

کد منبع بازی به‌صورت عمومی برای یادگیری، تست و توسعه منتشر شده است و هیچ فایل کپی‌رایت‌شده خارجی در پروژه وجود ندارد (تمام تصاویر اولیه و افکت‌های صوتی به‌صورت رویه‌ای تولید شده‌اند).
