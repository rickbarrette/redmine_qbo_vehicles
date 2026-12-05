# Vehicles

Each customer's vehicles are kept in Redmine, so a work order, estimate or invoice always shows which vehicle it's for.

## Finding a vehicle

**Vehicles** in the top menu lists every vehicle: VIN, customer, when it was last serviced and at what mileage. Search with any words, such as `2018 jeep wrangler`. Only vehicles matching every word are listed. If just one matches, it opens.

**Scan VIN** next to the search box uses the phone's camera to read a VIN barcode and find the vehicle.

## Adding a vehicle

Each vehicle has exactly one profile, tied to its VIN, and belongs to one customer. Search for the VIN before adding it, so it isn't added twice ([Sales](sop:Sales#2.2%20Vehicle%20Profiling)).

1. Open the customer and click **New Vehicle**.
2. Type the VIN, or tap **Scan VIN** and point the camera at the barcode on the driver's door jamb or the windshield sticker.
3. Save. The year, make and model are looked up from the VIN.

### Adding one from the vehicle

**Add by QR Code** on the customer page shows a QR code. Scan it with a phone that's signed in to Redmine, walk out to the vehicle and add it there with **Scan VIN**. With key tickets installed, the dialog can also print the code on an [intake form](doc:tickets/intake-forms).

## A vehicle's page

The vehicle's page lists its estimates, invoices and work orders, so its service history is in one place.

## Scanning tips

* Scanning needs the camera, so Redmine has to be opened over **https**.
* A scan only counts when it reads a real VIN (17 characters, no I, O or Q). If the VIN's check digit looks wrong, it has to read the same thing twice.
* Nothing is sent anywhere: the barcode is read on the phone.
