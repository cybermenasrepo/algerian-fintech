# Simplification Guide — Rural User Edition

## Design Philosophy

**Original app:** Built for urban, tech-savvy users familiar with fintech apps.
**Simplified app:** Built for a rural Algerian user who:
- May have a basic Android phone (4" screen, 1GB RAM)
- Has 3G or intermittent connectivity
- Reads Arabic as primary language
- Has not used a banking app before
- Navigates by recognizing icons, not reading labels

---

## Changes Made

### 1. Navigation: 5 tabs → 3 tabs

| Before | After |
|---|---|
| Accueil / Envoyer / QR Pay / Services / Historique | Accueil / Payer / Historique |
| QR Pay as a tab | QR Pay removed from main nav (feature too complex for rural users — Phase 3) |
| Send button in nav | Send is a full-screen flow launched from Home |

**Why:** Rural UX research shows that beyond 3 navigation options, low-literacy users cannot reliably identify the correct tab. Reducing to 3 eliminates "where do I go?" confusion.

---

### 2. Touch targets: 52dp → 64dp minimum

All interactive elements are now at least 64dp tall. Primary buttons are 72dp when they carry a sub-label.

**Why:** Cheap Android phones have less accurate touchscreens. Larger targets reduce mis-taps and frustration.

---

### 3. Typography: bumped +2–4px across the board

| Element | Before | After |
|---|---|---|
| Body text | 14px | 16px |
| Headings | 17px | 18–20px |
| Balance display | 32px | 36px |
| Button labels | 15px | 17px |

**Why:** Rural users often hold phones at arm's length or in bright sunlight. Larger text is readable without reading glasses.

---

### 4. Bilingual labels: French + Arabic on every element

Every label now shows both languages:
```
Envoyer de l'argent
إرسال الأموال
```

**Why:** Rural Algeria is Arabic-dominant. Many users read Arabic but not French. Showing both builds trust and reduces errors.

---

### 5. Preset amounts — no keyboard required

Send money and bill payments now show preset amounts:

**Send:** 500 / 1000 / 2000 / 5000 / 10 000 DZD
**Mobile recharge:** 500 / 1000 / 2000 DZD

**Why:** The most common transfers in rural Algeria are round numbers. Eliminating the keyboard for 80% of transactions removes a major friction point for users who are slow or uncomfortable with phone keyboards.

---

### 6. Contact avatars: 44dp → 56dp

Contact circles are larger with initials that are easier to identify at a glance.

**Why:** Rural users recognize people visually. The large avatar acts as a confirmation signal — "yes, that's the right person" — before tapping.

---

### 7. Transaction history: simplified cards

Before: dense list with multiple data points per row.
After: large card per transaction, prominent icon, bilingual name, amount in large text.

**Why:** Each transaction card is now scannable in under 1 second. Users can spot "I paid Sonelgaz" without reading every word.

---

### 8. Error messages: plain French + Arabic

Before: Technical errors ("Token invalid", "Balance insufficient")
After: Human language with action ("Solde insuffisant. Rechargez votre compte.")

---

### 9. Success screens: bigger, louder, bilingual

Success checkmarks are now 100dp with a bright green background. Text is large. Both languages are shown.

**Why:** Rural users need strong confirmation that a transaction worked. A small green tick is not enough — they need to feel certain.

---

## What Was NOT Changed

- Color scheme (dark + green) — familiar from prototype, consistent brand
- Authentication flow (OTP) — users are comfortable with SMS codes
- Backend API — completely unchanged, same endpoints
- Security model — PIN + JWT unchanged

---

## Accessibility Checklist

- [x] Minimum touch target 64dp
- [x] Text contrast ratio ≥ 4.5:1 (WCAG AA)
- [x] No information conveyed by color alone (icons always accompany color)
- [x] Bilingual labels (Arabic + French)
- [x] Preset amounts (no forced keyboard entry)
- [x] Large, visible error states
- [x] Clear success confirmation
- [ ] RTL (right-to-left) layout for Arabic — Phase 2
- [ ] Voice readout (TalkBack/VoiceOver) — Phase 2
- [ ] Offline balance cache — Phase 2
