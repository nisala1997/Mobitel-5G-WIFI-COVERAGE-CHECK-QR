# Mobitel-5G-WIFI-COVERAGE-CHECK-QR
Open gps.html over HTTPS for a one-time location check. The pin stays inside the reported GPS accuracy circle. Use QR-generator.html to create a QR code pointing to the hosted page.

Run `node build.cjs` to rebuild the HTML files from the templates and bundled libraries. No package installation is required.

## Coverage data

Mobitel_5G_Coverage_v5.1_polygons.kmz supplies 13,162 predicted 5G polygons. All three RSRP bands from −112 dBm upward count as covered. These are predictions, not a guarantee of indoor service. The source KMZ is not needed at runtime.

To regenerate coverage-v5.1.json from the original file, run:

    python convert.py Mobitel_5G_Coverage_v5.1_polygons.kmz
    node build.cjs

The converter merges adjacent bands and preserves holes. A GPS accuracy circle spanning covered and uncovered areas produces an uncertain result. Moving the pin tests the selected point. Esri provides street tiles independently.

The selected pin determines the predicted quality. Good starts at −105 dBm, Average at −109 dBm and Weak at −112 dBm. Shared boundaries use the stronger band. The GPS accuracy check uses the combined coverage area.
