# Annadatha: Farmer Support System 🌾

Annadatha is a multilingual mobile app that puts live market prices, crop-problem diagnosis, weather and direct trade in a farmer's hands. It bridges the gap between what farmers need on the ground and what modern technology can offer, in their own language, with voice support for people who find typing hard.

---

## 🚀 Key Features

### 📈 Live Mandi Prices & Price Alerts
- Daily crop prices from government mandi data, filterable by state.
- For every crop: lowest, average and highest price, price per kg, the **best market right now**, and a week-on-week trend.
- **Price alerts:** "tell me when tomato goes above ₹X". Alerts are checked on the server after each price update and delivered to an in-app inbox with an unread badge.
- Prices are stored in our own database, so the app stays fast and keeps working when the source site is slow or down. The date of the data is always shown.

### 🐛 Pest & Leaf Problem Detection
- On-device **TensorFlow Lite** model: the scan runs on the phone, without needing internet.
- Take a photo with the camera or pick one from the gallery.
- **Confidence guard:** if the model is less than 60% sure, the app asks for a clearer photo instead of guessing.
- Clear next steps for each diagnosis: risk level, natural / organic control methods, prevention, and a one-tap call to the **Kisan Helpline (1800-180-1551)**.
- Every scan is saved to a private history with its photo.
- Treatment content is stored in the database, so it can be reviewed and updated by agriculture experts without releasing a new app version.

### 🎙️ Voice in the Farmer's Language
- **Voice search** for crop prices in English, Hindi and Telugu. Saying "టమాటా", "टमाटर" or "tomato" finds the same crop.
- **Read aloud** for weather and pest advice, for farmers who find reading difficult.
- Crop names are shown in the farmer's own language where available.

### 🌦️ Weather & Planning
- Current weather for the farmer's location, with a read-aloud summary.
- **Smart Crop Calendar:** pick a crop and sowing date to get a timeline of tasks, with the next task highlighted.
- Crop guide with season, water, temperature, soil and harvest information.

### 🛒 Smart Marketplace
- Farmers post produce and inputs for sale, with photos and prices.
- A dedicated **retailer dashboard** with sales overview, inventory and support.

### 🏛️ Schemes & Support
- Government schemes, subsidies and a support section in one place.

### 🌐 Multi-Language Support
- Localized interface for Hindi, Telugu, Tamil, Marathi and English.

### 🔒 Secure Backend
- Built on Supabase with row-level security: every farmer can only read and change their own alerts, notifications, scans and photos.

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| App | Flutter (Dart) with a custom design system |
| Backend | Supabase: Auth, PostgreSQL with Row Level Security, Storage, Edge Functions |
| Price pipeline | Supabase Edge Function (TypeScript) + `pg_cron` / `pg_net` scheduled jobs |
| Machine Learning | TensorFlow Lite (on-device inference), Python (model training) |
| Voice | On-device speech-to-text and text-to-speech (`speech_to_text`, `flutter_tts`) |
| Charts | `fl_chart` |
| Localization | `easy_localization` |
| Payments | Razorpay Integration |

---

## 🧭 How It Works

```
Government mandi data (Agmarknet via data.gov.in)
        │  twice a day, scheduled
        ▼
Supabase Edge Function  ──►  PostgreSQL (prices, alerts, notifications)
        │                              ▲
        │ checks every price alert     │ reads
        ▼                              │
  In-app notifications  ◄───────  Flutter app  ──►  On-device TFLite pest model
                                       │
                                       └──►  Phone speech engines (voice in / voice out)
```

---

## 📊 Data Sources

- **Mandi prices:** Agmarknet, Ministry of Agriculture & Farmers Welfare, via the Open Government Data Platform India (data.gov.in).
- **Weather:** WeatherAPI.com.
- **Expert help:** Kisan Helpline, 1800-180-1551 (toll-free).

Mandi prices are wholesale *modal prices per quintal*. They are a guide and not what a farmer will necessarily receive after market charges.

---

## 🗺️ Roadmap

- [ ] Push notifications for price alerts when the app is closed (Firebase Cloud Messaging)
- [ ] Agriculture-expert review of all pest treatment content, and support for more pests and crops
- [ ] Voice search in Tamil and Marathi
- [ ] Live retailer analytics from real order data
- [ ] Offline caching of the latest prices and crop calendar
- [ ] Personalised government scheme matching

---

## ⚠️ Disclaimer

Pest and treatment guidance in the app is general advice only and does not replace an agriculture officer. Always read the product label, wear protective gear, and consult a local agriculture expert before using any pesticide.

---

## 📄 License

Released under the [MIT License](LICENSE).

---

*Developed with focus on accessibility and performance.*
