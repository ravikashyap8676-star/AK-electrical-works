AK ELECTRICAL WORKS - OWNER / STAFF ADMIN PANEL (PHASE 2 STARTER)

WHAT IS INCLUDED
- admin.html: Admin sign-in and product management screen
- admin.js / admin.css: Product add, edit, delete, photo upload
- firebase-config.js: Firebase Web App config placeholder
- firestore.rules / storage.rules: role-aware security rule templates
- Public website app.js updated to read active products from Firestore if Firebase is configured.
- Existing public catalogue remains as fallback until Firebase is connected.

IMPORTANT - NOT LIVE UNTIL FIREBASE SETUP
The Firebase Web App configuration is now filled in. The admin service is still not ready for real use until
Firebase Authentication (Email/Password), Firestore, and Storage are enabled and the security rules below
are correctly deployed with the Owner UID. Do not publish or use with real customer data before rules are configured and tested.

SETUP
1. Firebase Console -> Project settings -> Your apps -> Add app -> Web (</>).
2. Register the web app and copy its Firebase config into firebase-config.js.
3. Firebase Console -> Authentication -> Sign-in method -> enable Email/Password.
4. Authentication -> Users -> Add user for the Owner and each Staff member.
5. The Owner UID has already been inserted into BOTH firestore.rules and storage.rules for this project. Keep these rules files with this website package; do not replace the Owner UID with a staff UID.
6. Firestore Database -> create database. Publish firestore.rules.
7. Storage -> Get started. Publish storage.rules.
8. In Firestore, create the document users/8efOH2gnNhYAFJgGHFLboQkOKYN2 with the field role (string) = owner. This role document is required for the Admin page to show the dashboard.
9. For each staff account, create users/{STAFF_UID} with { "role": "staff" }.
   Only the Owner UID defined in the deployed Firestore rules can create/change these role records.
10. Upload this package's website files to the repository root (keep images/ folder), commit, and wait for Pages deployment.
11. Open https://YOUR_GITHUB_PAGES_URL/admin.html and sign in.

ROLE BEHAVIOR
- Owner: can add/edit/delete products and set internal price.
- Staff: can add/edit/delete product details but cannot change price; security rules enforce price unchanged.
- Public website: shows active products, not internal prices.
- Product photo upload uses Firebase Storage.

BUSINESS SETTINGS
Address: C-1, Khizarbad, New Friends Colony
WhatsApp: +91 93150 63332
Language: Hindi + English on public site
Public product pricing: enquiry on WhatsApp
Business hours: not published because "12" was ambiguous.

SECURITY
- Never put Firebase service-account JSON/private keys in website files.
- Replace owner UID placeholders before deploying rules.
- Firebase web apiKey is a public client config value; security comes from Auth and rules, not hiding this key.
- Keep Owner account credentials private. Use unique passwords.
- Current implementation uses Firestore client-side rules; do not add payment or sensitive customer records without further security design.

OWNER ROLE SETUP - DO THIS BEFORE TESTING ADMIN
- Firebase Console -> Firestore Database -> Data -> users collection.
- Click Add document. Set Document ID to the Owner UID shown in Authentication Users.
- Add field: role | string | owner. Save.
- Do not store passwords in Firestore. Do not share service-account JSON or private keys.


PUBLIC CATALOGUE SYNC CHECK
- Public catalogue queries products where active == true.
- In Firestore Rules, public read is permitted only for active product documents.
- For the current deployed rules, change the products read condition from
  allow read: if isAdmin();
  to
  allow read: if resource.data.active == true || isAdmin();
  Keep the existing create/update/delete and user/backups rules unchanged.
- Publish the rules, then refresh the public website. Do not replace the full
  deployed rules file with this package's older template if it would remove
  existing backup or nested-user permissions.
- The public catalogue deliberately whitelists name, category, description and
  imageUrl only; internal price is not used or rendered.


ADDITIONAL VALIDATION NOTES
- Public catalogue now treats Firestore as authoritative after a successful read:
  an empty active-products query displays no products (not sample placeholders).
- Product rendering escapes text and image URLs are restricted to HTTPS or local
  images paths. Enquiry-cart names are escaped before insertion into HTML.
- Admin photo uploads are client-validated as images under 5 MB; Storage Rules
  remain the authoritative enforcement.
- Owner can clear an existing internal price by leaving the price field blank
  and saving. Staff updates never write the price field.
- Confirm that the live Firestore Rules' Owner UID/role logic matches the actual
  Owner account. Do not publish the package's rules blindly over existing rules.
- Old product photos are not automatically deleted when replaced; Storage cleanup
  should be a separate reviewed task to avoid deleting shared images.


BULK IMPORT (OWNER ONLY)
- Open admin.html and sign in as Owner.
- The Bulk Import section appears only for Owner. Choose bulk-import-products.json from this package.
- Review the validation message, then click Import new products and confirm.
- Import uses each productId as the Firestore document ID. Existing IDs are skipped, never overwritten.
- Prices are omitted entirely. Stock is saved as stockQty. Product image defaults to images/logo.png until real photos are added.
- The file contains only the 760 rows from READY TO IMPORT. Rows in ADD QTY LATER and HOLD - REVIEW are excluded.
- Firestore rules must allow Owner to create product documents. Import runs in chunks of at most 400 writes.
- Upload the ZIP contents to repository root (extract first); do not upload this ZIP as a single repository file.
