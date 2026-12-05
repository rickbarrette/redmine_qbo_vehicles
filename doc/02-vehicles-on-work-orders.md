# Vehicles on work orders and invoices

## Work orders

Pick the **Vehicle** on the work order form. Only the customer's vehicles are offered.

To start a work order for a vehicle, tick it in the customer's vehicle list and click **New issue**. The vehicle comes up already picked. Ticking it before **Add Appointment** works the same way.

### The vehicle in subjects and descriptions

* `{{vehicle}}` in a subject or description becomes the vehicle when the work order is saved, for example *Inspected {{vehicle}} for {{customer}}*.
* `<VEHICLE>` in a subject works too, for example in an issue template: `Frame Evaluation // <VEHICLE>`.

Subtasks created from an estimate get the parent's vehicle when none is picked.

## Creating work orders from an estimate

The [Create issues](doc:qbo/issues-from-estimates) page has a **Vehicle** for all the new work orders. It's already picked: the appointment's vehicle, or the customer's vehicle whose VIN is on the estimate. If none matches, the page says so. Pick one before creating them.

## Estimates and invoices

The QuickBooks **VIN** and **Mileage** boxes on the estimate and invoice editor are filled in for you:

* On an estimate, the VIN box suggests the customer's vehicles.
* When time or estimates are [imported into an invoice](doc:qbo/invoices), the VIN is the work orders' vehicle and the mileage is the highest **Mileage** entered on those work orders.
* An invoice made from an estimate with no VIN gets its work orders' vehicle.

**One vehicle per invoice**: an invoice whose work orders are for different vehicles won't save. Bill each vehicle on its own invoice.

## Appointments and key tickets

* Appointments have a **Vehicle**, shown on the calendar and its tooltips. On an appointment without one, **Add Vehicle** creates it for the customer and sets it on the appointment.
* An appointment added from an estimate gets the customer's vehicle with the estimate's VIN.
* The vehicle is printed on key tickets and intake forms. Their QR code opens the vehicle, or adds one when there isn't one yet.
* Reminder emails can include the vehicle.
