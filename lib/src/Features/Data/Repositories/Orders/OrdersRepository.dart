import 'package:delivery/src/Features/Data/Decodables/Order/OrderDecodable.dart';
import '../../../../Base/AppError/AppError.dart';
import '../../../../Base/Constants/ErrorMessages.dart';
import '../../../../Services/FirebaseServices/FirebaseRealTimeDatabaseService/Interfaces/Interfaces.dart';
import '../../../../Services/FirebaseServices/FirebaseRealTimeDatabaseService/Services/RealtimeDataBaseService.dart';

abstract class OrderRepository {
  Future<OrderDecodable> createOrder({ required OrderDecodable order });
  Future<OrderDecodable> updateOrder({ required String localId, required OrderDecodable order });
  Future<OrderListDecodable> getOrders({ required String localId });
  Future<OrderDecodable> getOrder({ required String localId, required String orderId });
}

class DefaultOrderRepository extends OrderRepository {

  final String _path = "orders/";

  // * Dependencies
  final RealtimeDataBaseService _realtimeDataBaseService;

  DefaultOrderRepository({ RealtimeDataBaseService? realtimeDataBaseService })
      : _realtimeDataBaseService = realtimeDataBaseService ?? DefaultRealtimeDatabaseService();

  @override
  Future<OrderDecodable> createOrder({ required OrderDecodable order }) async {
    var path = _path + order.userId;
    try {
      final orderList = await getOrders(localId: order.userId);
      orderList.orders.add(order);
      await _realtimeDataBaseService.putData(bodyParameters: orderList.toMap(), path: path);
      return order;
    } on Failure catch (f) {
      return Future.error(f.error);
    }
  }

  @override
  Future<OrderListDecodable> getOrders({ required String localId }) async {
    try {
      final response = await _realtimeDataBaseService.getData(path: _path + localId);
      final order = OrderListDecodable.fromMap(response);
      return order;
    } on Failure catch(f) {
      return OrderListDecodable(orders: []);
    }
  }

  @override
  Future<OrderDecodable> getOrder({ required String localId, required String orderId }) async {
    try {
      final orders = await getOrders(localId: localId);
      return orders.orders.firstWhere((order) => order.orderId == orderId);
    } on Failure catch (f) {
      return Future.error(f.error);
    }
  }

  @override
  Future<OrderDecodable> updateOrder({ required String localId, required OrderDecodable order }) async {
    var path = _path + order.userId;
    try {
      var orders = await getOrders(localId: localId);
      orders.orders = orders.orders.map((value) {
         if (value.orderId == order.orderId) {
           return order;
         } else {
           return value;
         }
      }).toList();
      final result = await _realtimeDataBaseService.putData(bodyParameters: orders.toMap(), path: path);
      return OrderDecodable.fromJson(result);
    } on Failure catch (f) {
      return Future.error(f.error);
    }
  }
}