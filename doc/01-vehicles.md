# Vehicles

Each customer's vehicles are kept in Redmine, so a work order, estimate or invoice always shows which vehicle it's for.

## Finding a vehicle

**Vehicles** in the top menu lists every vehicle: VIN, customer, when it was last serviced and at what mileage. Search with any words, such as `2018 jeep wrangler`. Only vehicles matching every word are listed. If just one matches, it opens.

**Scan VIN** next to the search box uses the phone's camera to read a VIN barcode and find the vehicle.

Redmine's own search (top right) finds vehicles too, if you're allowed to view them.

## Adding a vehicle

> [!IMPORTANT]
> Search for the VIN first, so the same vehicle isn't added twice.

1. Open the customer and click **New Vehicle**.
2. Type the VIN, or tap **Scan VIN** and point the camera at the barcode on the driver's door jamb or the windshield sticker.
3. Save. The year, make and model are looked up from the VIN.

### Adding one from the vehicle

**Add by QR Code** on the customer page shows a QR code. Scan it with a phone that's signed in to Redmine, walk out to the vehicle and add it there with **Scan VIN**.

## A vehicle's page

The vehicle's page lists its estimates, invoices and work orders, so its service history is in one place.

## Finding issues by vehicle

On the issues list, add the **Vehicle year**, **Vehicle make** or **Vehicle model** filter to list issues for some vehicles only, such as Jeep Wranglers from 2007 to 2018. **Is not** and **none** also list issues with no vehicle. The same three can be added as columns, to sort or group the list by them. Save the list as a query to use it again.

## Scanning tips

* Scanning needs the camera, so Redmine has to be opened over **https**.
* A scan only counts when it reads a real VIN (17 characters, no I, O or Q). If the VIN's check digit looks wrong, it has to read the same thing twice.
* Nothing is sent anywhere: the barcode is read on the phone.
