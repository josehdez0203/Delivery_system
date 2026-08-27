import 'dart:convert';
import 'package:delivery/src/Features/Data/Decodables/DeliveryAddress/DeliveryAddressDecodable.dart';
import 'package:delivery/src/Features/Data/Decodables/PaymentMethods/PaymentMethodsDecodable.dart';
import 'package:delivery/src/Managers/Places/Decodables/PlaceList/PlaceListDecodable.dart';

class OrderListDecodable {
  List<OrderDecodable> orders;

  OrderListDecodable({
    required this.orders,
  });

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() {
    return {
      'orders': orders.map((order) => order.toMap()).toList(),
    };
  }

  factory OrderListDecodable.fromMap(Map<String, dynamic> json) {
    return OrderListDecodable(
      orders: json['orders'] == null
          ? []
          : List<OrderDecodable>.from(
          json['orders'].map((order) => OrderDecodable.fromJson(order))),
    );
  }

  static OrderListDecodable getEmptyOrders() {
    return OrderListDecodable(orders: []);
  }
}

class OrderDecodable {
  String orderId;
  PlaceDetailDecodable place;
  String userId;
  double totalAmount;
  double totalAmountToPay;
  double deliveryFee;
  double fee;
  bool needCutlery;
  String status;
  DeliveryAddressDecodable deliveryAddress;
  PaymentMethodDecodable paymentMethod;
  List<PlaceProductDecodable> products;
  String deliveryTime;
  String deliveryNotes;
  double courierTip;

  OrderDecodable({
    required this.orderId,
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
    required this.courierTip
  });

   factory OrderDecodable.fromJson(Map<String, dynamic> json) => OrderDecodable(
      orderId: json["orderId"],
      place: PlaceDetailDecodable.fromMap(json["place"]),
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
      deliveryAddress:
          DeliveryAddressDecodable.fromMap(json["deliveryAddress"]),
      paymentMethod: _parsePaymentMethod(json["paymentMethod"]),
      products: json["products"] == null
          ? []
          : List<PlaceProductDecodable>.from(
              json["products"]!.map((x) => PlaceProductDecodable.fromJson(x))));


  Map<String, dynamic> toMap() {
    return {
      "orderId": orderId,
      "place": place.toMap(),
      "userId": userId,
      "totalAmount": totalAmount,
      "totalAmountToPay": totalAmountToPay,
      "deliveryFee": deliveryFee,
      "fee": fee,
      "needCutlery": needCutlery,
      "status": status,
      "deliveryAddress": deliveryAddress.toMap(),
      "paymentMethod": paymentMethod.toMap(),
      "products": List<dynamic>.from(products.map((x) => x.toJson())),
      "deliveryTime": deliveryTime,
      "deliveryNotes": deliveryNotes,
      "courierTip": courierTip,
    };
  }

  static PaymentMethodDecodable _parsePaymentMethod(dynamic paymentMethod) {
    if (paymentMethod is String) {
      try {
        final parsed = Map<String, dynamic>.from(jsonDecode(paymentMethod));
        return PaymentMethodDecodable.fromMap(parsed);
      } catch (e) {
        throw 'Error al parsear paymentMethod: $paymentMethod';
      }
    } else if (paymentMethod is Map<String, dynamic>) {
      return PaymentMethodDecodable.fromMap(paymentMethod);
    } else {
      throw 'Formato inesperado para paymentMethod: $paymentMethod';
    }
  }
}



