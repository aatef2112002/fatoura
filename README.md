# Fatoura — Arabic Invoicing App

Live demo: https://melodic-granita-3a0788.netlify.app

A Flutter web app for freelancers and small shops in Egypt: create invoices with line items, VAT, paid tracking, export them as PDF, and see monthly totals. Full Arabic UI with RTL layout.

## Features

- Email and password sign-in; each account sees only its own data.
- Invoices with multiple line items, VAT rate, date and paid status.
- Automatic invoice numbers (INV-0001, INV-0002...) generated inside a Firestore transaction, so two devices can never get the same number.
- PDF export and share for any invoice.
- Monthly report: total, paid, unpaid and VAT collected, with month navigation.
- Business profile (name, tax number, phone, address) printed on the invoice.

## Tech stack

Flutter (Material 3, RTL, Arabic localization) - Riverpod - Cloud Firestore - Firebase Authentication - pdf + printing - Netlify for the web build.

## Security

Firestore security rules restrict every read and write to the signed-in owner under fatoura_users/{uid}. Signed-out requests and other accounts are denied.

## Run locally

flutter pub get
flutter run -d chrome

Requires a Firebase project with Email/Password enabled and a generated firebase_options.dart.