# Mobitel-5G-WIFI-COVERAGE-CHECK-QR
Open gps.html over HTTPS for a one-time location check. The pin stays inside the reported GPS accuracy circle. Use QR-generator.html to create a QR code pointing to the hosted page.

Run `node build.cjs` to rebuild the HTML files from the templates and bundled libraries. No package installation is required.

## Coverage data

The page embeds overlay.png from the supplied KMZ. Its internal layer name references 4G and its legend was missing. Verify the technology and coverage threshold before relying on the displayed 5G result. The check uses pixel opacity and location accuracy. Street tiles are requested from Esri.
