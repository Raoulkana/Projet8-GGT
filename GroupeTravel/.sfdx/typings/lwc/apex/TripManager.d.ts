declare module "@salesforce/apex/TripManager.createTrip" {
  export default function createTrip(param: {accountId: any, destination: any, startDate: any, endDate: any, numberOfParticipants: any, totalCost: any}): Promise<any>;
}
declare module "@salesforce/apex/TripManager.updateTrip" {
  export default function updateTrip(param: {tripId: any, destination: any, startDate: any, endDate: any, numberOfParticipants: any, totalCost: any, status: any}): Promise<any>;
}
declare module "@salesforce/apex/TripManager.deleteTrip" {
  export default function deleteTrip(param: {tripId: any}): Promise<any>;
}
declare module "@salesforce/apex/TripManager.getTripById" {
  export default function getTripById(param: {tripId: any}): Promise<any>;
}
declare module "@salesforce/apex/TripManager.getTripsById" {
  export default function getTripsById(param: {tripIds: any}): Promise<any>;
}
declare module "@salesforce/apex/TripManager.getAllTrips" {
  export default function getAllTrips(): Promise<any>;
}
