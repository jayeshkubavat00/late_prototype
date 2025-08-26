import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookerId;
  final String name;
  final String phone;
  final String email;
  final String seats;
  final String requestStatus;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLon;
  final DateTime createdAt;

  BookingModel({
    required this.bookerId,
    required this.name,
    required this.email,
    required this.seats,
    required this.requestStatus,
    required this.phone,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLon,
    required this.createdAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> data) {
    return BookingModel(
        bookerId: data["bookerId"] ?? "",
        name: data["name"] ?? "",
        email: data["email"] ?? "",
        seats: data["seats"] ?? "",
        phone: data["phone"] ?? "",
        pickupAddress: data["pickupAddress"] ?? "",
        pickupLat: (data["pickupLat"] ?? 0).toDouble(),
        pickupLon: (data["pickupLon"] ?? 0).toDouble(),
        createdAt:
            DateTime.tryParse(data["createdAt"].toString()) ?? DateTime.now(),
        requestStatus: data['request_status'].toString());
  }

  Map<String, dynamic> toMap() {
    return {
      "bookerId": bookerId,
      "name": name,
      "phone": phone,
      "pickupAddress": pickupAddress,
      "pickupLat": pickupLat,
      "pickupLon": pickupLon,
      "createdAt": createdAt,
    };
  }
}

class RideModel {
  final String tripId; // Firestore document ID
  final String creatorId; // ✅ added
  final String name;
  final String car;
  String seats;
  final String vehicleNumber;
  final String duration;
  final String co2;
  final String price;
  String status;
  final String image;
  final String from;
  final String to;
  final double fromLat;
  final double fromLong;
  final double toLat;
  final String createAt;

  final double toLong;
  final List<BookingModel> bookings;

  RideModel({
    required this.createAt,
    required this.tripId,
    required this.creatorId, // ✅ required
    required this.vehicleNumber,
    required this.name,
    required this.status,
    required this.car,
    required this.seats,
    required this.duration,
    required this.co2,
    required this.price,
    required this.image,
    required this.from,
    required this.to,
    required this.fromLat,
    required this.fromLong,
    required this.toLat,
    required this.toLong,
    required this.bookings,
  });

  factory RideModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RideModel(
      createAt: data["createdAt"].toString(),
      tripId: doc.id,
      creatorId: data["creatorId"] ?? "", // ✅ set creatorId
      vehicleNumber: data["vehicleNumber"].toString(),
      name: data["creatorName"] ?? "Unknown",
      car: data["creatorVehicleName"] ?? "Car",
      seats: (data["seatsAvailable"] ?? 0).toString(),
      duration: data["tripTime"].toString(),
      status: data["status"].toString(),
      co2: "N/A",
      price: (data["price"] ?? 0).toString(),
      image: "",
      from: data["fromLocation"]?["fromAddress"] ?? "Unknown",
      fromLat: (data["fromLocation"]?["lat"] ?? 0).toDouble(),
      fromLong: (data["fromLocation"]?["lon"] ?? 0).toDouble(),
      to: data["toAddress"]?["city"] ?? "Unknown",
      toLat: (data["toAddress"]?["lat"] ?? 0).toDouble(),
      toLong: (data["toAddress"]?["lon"] ?? 0).toDouble(),
      bookings: (data["bookings"] as List<dynamic>? ?? [])
          .map((b) => BookingModel.fromMap(b))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "creatorId": creatorId, // ✅ include creatorId in map
      "vehicleNumber": vehicleNumber,
      "creatorName": name,
      "creatorVehicleName": car,
      "seatsAvailable": seats,
      "tripTime": duration,
      "co2": co2,
      "price": price,
      "image": image,
      "fromLocation": {
        "fromAddress": from,
        "Lat": fromLat,
        "Lon": fromLong,
      },
      "toLocation": {
        "toAddress": to,
        "Lat": toLat,
        "Lon": toLong,
      },
      "bookings": bookings.map((b) => b.toMap()).toList(),
    };
  }
}
