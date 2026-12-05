# ☕ Kape De Lorenzo

> *"Pag malungkot ka, inom ka lang ng kape. Sigurado malungkot ka pa rin… at least nakapag-kape ka!"*

A Filipino coffee shop ordering app built with **Flutter**. It runs on Android, iOS and the web.

**Live demo:** _add your Vercel link here_

<p align="center">
  <img src="docs/screenshots/1_landing.png" width="180" alt="Landing page">
  <img src="docs/screenshots/2_home.png" width="180" alt="Barista's Favorites">
  <img src="docs/screenshots/3_menu.png" width="180" alt="Menu">
</p>
<p align="center">
  <img src="docs/screenshots/4_customize.png" width="180" alt="Customize a drink">
  <img src="docs/screenshots/5_checkout.png" width="180" alt="Checkout">
  <img src="docs/screenshots/6_receipt.png" width="180" alt="Sales invoice">
</p>

## Features

- **Barista's Favorites:** an auto-playing carousel with orbiting coffee beans; the dots fill up as a timer before the next pick.
- **Full menu:** 41 items across Hot Coffee, Iced Coffee, Non-Coffee, Pastries, Toast and Desserts, each with a real cut-out photo.
- **Drink customization:** size, ice level, sugar level, milk type, extra espresso shots, syrups and whipped cream, with live price updates.
- **Checkout:** Dine in, Take out or Delivery (with address validation), paid Over the Counter, Cash on Delivery or **QR Ph** (scannable QR code).
- **Sales invoice:** modeled on a real Philippine (BIR-style) receipt, with a 12% VAT breakdown. It can be exported as a **real PDF** (80 mm thermal paper, Code 128 barcode + QR) to print or share.
- **Order history & favorites:** saved on the device; any past order can be reordered.
- **Smooth animations throughout:** hero transitions, staggered entrances, a printing receipt, a sliding nav bar and more.

## Tech stack

| | |
|---|---|
| Framework | Flutter 3.47 (Dart 3.13) |
| PDF & printing | [`pdf`](https://pub.dev/packages/pdf), [`printing`](https://pub.dev/packages/printing) |
| QR / barcodes | [`barcode`](https://pub.dev/packages/barcode) |
| Local storage | [`shared_preferences`](https://pub.dev/packages/shared_preferences) |
| Hosting | Vercel (Flutter web build) |

Everything else (the logo, animations and UI) is built with plain Flutter widgets and `CustomPainter`.

## Run it locally

```bash
flutter pub get
flutter run -d chrome     # or: flutter run   (Android emulator / phone)
flutter test              # 5 tests: receipt math, saving, PDF and a full order flow
```

## Deploy to Vercel

The repo includes a `vercel.json` that downloads Flutter during the build and serves `build/web`.

1. Push this folder to a GitHub repository.
2. On [vercel.com](https://vercel.com) choose **Add New → Project**, import the repository and click **Deploy**.
   Leave the settings at their defaults; `vercel.json` provides them.
3. The first build takes about 3–5 minutes, since it downloads Flutter. Every later `git push` redeploys automatically.

## Project structure

```
lib/
  main.dart            App setup, theme, phone frame on wide screens
  data.dart            Menu, customization, cart, orders, VAT math
  store.dart           Saved order history, favorites, delivery address
  screens/             Landing, Home, Menu, Details, Bag, QR payment, Receipts…
  services/            PDF sales invoice
  widgets/             Logo, animations, receipt, cards, sheets
assets/
  photos/              Menu photos (see CREDITS.md)
  fonts/               DM Serif Display (OFL) and Roboto (Apache 2.0)
```

## Credits

- **Photos:** from [Wikimedia Commons](https://commons.wikimedia.org) under CC0, CC BY and CC BY-SA licenses. Backgrounds were removed and the images resized. The photographer and license for every photo are listed in [`assets/photos/CREDITS.md`](assets/photos/CREDITS.md).
- **Fonts:** DM Serif Display (SIL Open Font License, see [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)) and Roboto (Apache 2.0).
- **Logo:** original, drawn in code (`lib/widgets/logo.dart`).

The store details on the receipt (TIN, MIN, address, phone) are **sample values** for this school project.

## Author

**John Lorence Valios**, BSIT student
