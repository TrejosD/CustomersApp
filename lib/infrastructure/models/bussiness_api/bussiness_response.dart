// To parse this JSON data, do
//
//     final bussinessResponse = bussinessResponseFromJson(jsonString);

class BussinessResponse {
  final String id;
  final String name;
  final String description;
  final String address;
  final List<Position> positions;
  final List<ProductDB> products;
  final int defaultAppointmentTime;
  final Schedule schedule;
  final Compass compassGPS;
  final ContactInfo contactInfo;
  final int doneServices;
  final List<String> customerComments;
  final int followers;
  final double rate;

  BussinessResponse({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.positions,
    required this.products,
    required this.defaultAppointmentTime,
    required this.schedule,
    required this.compassGPS,
    required this.contactInfo,
    required this.doneServices,
    required this.customerComments,
    required this.followers,
    required this.rate,
  });

  factory BussinessResponse.fromJson(Map<String, dynamic> json) =>
      BussinessResponse(
        id: json["_id"],
        name: json["name"],
        description: json["description"],
        address: json["address"],
        positions: List<Position>.from(
          json["positions"].map((x) => Position.fromJson(x)),
        ),
        products: List<ProductDB>.from(
          json["products"].map((x) => ProductDB.fromJson(x)),
        ),
        defaultAppointmentTime: json["defaultAppointmentTime"] ?? 30,
        schedule: Schedule.fromJson(
          json["schedule"] ?? {"days": [], "startYourney": 0, "endYourney": 0},
        ),
        compassGPS: Compass.fromJson(json["compassGPS"]),
        contactInfo: ContactInfo.fromJson(
          json["contactInfo"] ?? {"email": '', "number": '', "social": []},
        ),
        doneServices: json["doneServices"] ?? 0,
        customerComments: List<String>.from(
          json["customerComments"].map((x) => x),
        ),
        followers: json["followers"] ?? 0,
        rate: json["rate"]?.toDouble() ?? 0.0,
      );
}

class Compass {
  final String type;
  final List<dynamic> coordinates;

  Compass({required this.type, required this.coordinates});

  factory Compass.fromJson(Map<String, dynamic> json) => Compass(
    type: json["type"],
    coordinates: List<dynamic>.from(json["coordinates"].map((x) => x)),
  );
}

class ContactInfo {
  final String email;
  final String number;
  final List<String> social;

  ContactInfo({
    required this.email,
    required this.number,
    required this.social,
  });

  factory ContactInfo.fromJson(Map<String, dynamic> json) => ContactInfo(
    email: json["email"],
    number: json["number"],
    social: List<String>.from(json["social"]),
  );
}

class Position {
  final String name;
  final List<ProductDB> products;

  Position({required this.name, required this.products});

  factory Position.fromJson(Map<String, dynamic> json) => Position(
    name: json["name"],
    products: List<ProductDB>.from(
      json["products"].map((x) => ProductDB.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "products": List<dynamic>.from(products.map((x) => x.toJson())),
  };
}

class ProductDB {
  final String name;
  final int time;
  final int price;
  final String id;

  ProductDB({
    required this.name,
    required this.time,
    required this.price,
    required this.id,
  });

  factory ProductDB.fromJson(Map<String, dynamic> json) => ProductDB(
    name: json["name"],
    time: json["time"],
    price: json["price"],
    id: json["_id"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "time": time,
    "price": price,
    "_id": id,
  };
}

class Schedule {
  final List<int> days;
  final String startYourney;
  final String endYourney;

  Schedule({
    required this.days,
    required this.startYourney,
    required this.endYourney,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
    days: List<int>.from(json["days"].map((x) => x)),
    startYourney: json["startYourney"],
    endYourney: json["endYourney"],
  );
}
