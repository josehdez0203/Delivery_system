import 'package:delivery/src/Features/Domain/Entities/DeliveryAddress/DeliveryAddressEntity.dart';
import 'package:delivery/src/Features/Domain/Entities/PaymentMethods/PaymentMethodsEntity.dart';
import 'package:delivery/src/Features/Domain/Entities/Places/PlaceList/PlaceListEntity.dart';
import 'package:delivery/src/Features/Presentation/Shared/MainCoordinator/MainCoordinator.dart';
import 'package:delivery/src/Utils/Helpers/Checkout/CheckoutHelper.dart';
import 'dart:convert';

/*
  Order status can be:
  "Not Confirmed" - The order is empty or not confirmed by the user.
  "Confirmed" - The order is confirmed and payed it by the user.
  "Preparing" - The place is preparing the order.
  "OnTheWay" - The rider is on the way with the order.
  "Completed" - The user have ther order and every body is happy.
  "NotCompleted" - Something bad happened and the order was not delivered to the user by the place.

  Delivery Time can be:
  "ASAP" - As soon as posible
  "Date" - Pending feature
*/

/// Enum for OrderStatus with string representation.
enum OrderStatus {
  notConfirmed("Not Confirmed"),
  confirmed("Confirmed"),
  preparing("Preparing"),
  onTheWay("OnTheWay"),
  completed("Completed"),
  notCompleted("NotCompleted");

  final String value;

  const OrderStatus(this.value);

  /// Convert a string to an OrderStatus enum.
  static OrderStatus fromString(String status) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == status,
      orElse: () => throw ArgumentError("Invalid OrderStatus: $status"),
    );
  }

  /// Convert the enum to a string.
  @override
  String toString() => value;
}

/// Enum for DeliveryTime with string representation.
enum DeliveryTime {
  asap("ASAP"),
  date("Date");

  final String value;

  const DeliveryTime(this.value);

  /// Convert a string to a DeliveryTime enum.
  static DeliveryTime fromString(String time) {
    return DeliveryTime.values.firstWhere(
      (e) => e.value == time,
      orElse: () => throw ArgumentError("Invalid DeliveryTime: $time"),
    );
  }

  /// Convert the enum to a string.
  @override
  String toString() => value;
}

class OrderListEntity {
  final List<OrderListEntity> orders;

  OrderListEntity({
    required this.orders,
  });

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() {
    return {
      'orders': orders.map((order) => order.toJson()).toList(),
    };
  }

  factory OrderListEntity.fromMap(Map<String, dynamic> json) {
    return OrderListEntity(
      orders: List<OrderListEntity>.from(
          json['orders'].map((order) => OrderListEntity.fromMap(order))),
    );
  }

  static OrderListEntity getEmptyOrders() {
    return OrderListEntity(orders: []);
  }
}

class OrderEntity {
  late String orderId;
  late PlaceDetailEntity place;
  late String userId;
  late double totalAmount;
  late double totalAmountToPay;
  late double deliveryFee;
  late double fee;
  late bool needCutlery;
  late String status;
  late DeliveryAddressEntity deliveryAddress;
  late PaymentMethodEntity paymentMethod;
  late List<ProductOrderEntity> products;
  late String deliveryTime;
  late String deliveryNotes;
  late double courierTip;

  OrderEntity(
      {required this.orderId,
      required this.place,
      required this.userId,
      required this.totalAmount,
      required this.totalAmountToPay,
      required this.deliveryFee,
      required this.fee,
      required this.needCutlery,
      required this.status,
      required this.deliveryAddress,
      required this.paymentMethod,
      required this.products,
      required this.deliveryTime,
      required this.deliveryNotes,
      required this.courierTip});

  OrderEntity.fromPlace({required this.place}) {
    orderId = CheckoutHelper.generateUuid();
    userId = MainCoordinator.sharedInstance?.userUid ?? "";
    totalAmount = 0;
    totalAmountToPay = 0;
    deliveryFee = 1.99; // You can set this dynamic from remote config file 😉
    fee = 3.99; // You can set this dynamic from remote config file 😉
    needCutlery = false;
    status = OrderStatus.notConfirmed.toString();
    deliveryAddress = DeliveryAddressEntity.getEmptyDeliveryAddress();
    paymentMethod = PaymentMethodEntity.getEmptyPaymentMethod();
    products = [];
    deliveryTime = DeliveryTime.asap.toString();
    deliveryNotes = "";
    courierTip = 0.0;
  }

  factory OrderEntity.fromJson(Map<String, dynamic> json) => OrderEntity(
      orderId: json["orderId"],
      place: PlaceDetailEntity.fromMap(json["place"]),
      userId: json["userId"],
      totalAmount: json["totalAmount"]?.toDouble(),
      totalAmountToPay: json["totalAmountToPay"]?.toDouble(),
      deliveryFee: json["deliveryFee"]?.toDouble(),
      fee: json["fee"]?.toDouble(),
      needCutlery: json["needCutlery"],
      status: json["status"],
      deliveryTime: json["deliveryTime"],
      deliveryNotes: json["deliveryNotes"],
      courierTip: json["courierTip"],
      deliveryAddress: DeliveryAddressEntity.fromMap(json["deliveryAddress"]),
      paymentMethod: PaymentMethodEntity.fromMap(json["paymentMethod"]),
      products: json["products"] == null
          ? []
          : List<ProductOrderEntity>.from(
              json["products"]!.map((x) => ProductOrderEntity.fromJson(x))));
  
  Map<String, dynamic> toJson() => {
        "orderId": orderId,
        "place": place,
        "userId": userId,
        "totalAmount": totalAmount,
        "totalAmountToPay": totalAmountToPay,
        "deliveryFee": deliveryFee,
        "fee": fee,
        "needCutlery": needCutlery,
        "status": status,
        "deliveryTime": deliveryTime,
        "deliveryNotes": deliveryNotes,
        "courierTip": courierTip,
        "deliveryAddress": deliveryAddress.toMap(),
        "paymentMethod": paymentMethod.toJson(),
        "products": List<dynamic>.from(products.map((x) => x.toMap())),
      };

  bool isEmpty() {
    return products.isEmpty;
  }

  bool deliveryTimeIsAsap() {
    return deliveryTime == "ASAP";
  }

  bool hasCourierTip() {
    return courierTip != 0;
  }

  updateTotalPrice() {
    totalAmount = 0;
    totalAmountToPay = 0;
    products.forEach((product) {
      totalAmount = totalAmount + product.totalPrice;
    });
    totalAmountToPay = totalAmount + deliveryFee + fee + courierTip;
  }
}

class ProductOrderEntity {
  String id;
  int amount;
  List<String> imgs;
  String productDescription;
  String productName;
  double productPrice;
  List<PlaceProductExtrasEntity> options;
  double get totalPrice => _getTotalPrice();

  ProductOrderEntity({
    required this.amount,
    required this.id,
    required this.imgs,
    required this.productDescription,
    required this.productName,
    required this.productPrice,
    required this.options,
  });

  factory ProductOrderEntity.fromJson(Map<String, dynamic> json) {
    try {
      return ProductOrderEntity(
        amount: json["amount"],
        id: json["id"],
        imgs: json["imgs"] == null
            ? []
            : List<String>.from(json["imgs"].map((x) => x)),
        productDescription: json["productDescription"],
        productName: json["productName"],
        productPrice: json["productPrice"]?.toDouble() ?? 0.0,
        options: json["options"] == null
            ? []
            : List<PlaceProductExtrasEntity>.from(
                (json["options"] as List<dynamic>).map((option) {
                  try {
                    return PlaceProductExtrasEntity.fromJson(option);
                  } catch (e) {
                    print('Error al mapear una opción: $e');
                  }
                }),
              ),
      );
    } catch (e, stackTrace) {
      print('Error en ProductOrderEntity.fromJson: $e');
      print('StackTrace: $stackTrace');
      rethrow; // Vuelve a lanzar el error para identificar el problema
    }
  }

  Map<String, dynamic> toMap() => {
        "amount": amount,
        "id": id,
        "imgs": List<dynamic>.from(imgs.map((x) => x)),
        "productDescription": productDescription,
        "productName": productName,
        "productPrice": productPrice,
        "options": options == null
            ? []
            : List<dynamic>.from(options.map((x) => x.toJson())),
      };

  double _getTotalPrice() {
    double totalPrice = productPrice;
    options.forEach((option) {
      option.extras.forEach((extra) {
        if (extra.isSelected) {
          totalPrice = totalPrice + extra.price;
        }
      });
    });
    totalPrice = totalPrice * amount;
    return totalPrice;
  }
}


/*
You can use this method to check if a key exists in the map and it gives you a clue as to which key may be
giving you problems when parsing the JSON from the database.
*/
T? _safeParseKey<T>(Map<String, dynamic> json, String key) {
  try {
    if (!json.containsKey(key)) {
      print('Warning: Key "$key" not found in JSON.');
      return null;
    }
    final value = json[key];
    if (value is T || value == null) {
      return value as T?;
    } else {
      throw 'The value for key "$key" is not of the expected type ($T). Value found: $value';
    }
  } catch (e) {
    print('Error processing key "$key": $e');
    return null;
  }
}
