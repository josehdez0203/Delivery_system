import 'package:delivery/src/Features/Data/Decodables/Order/OrderDecodable.dart';
import 'package:delivery/src/Features/Domain/Entities/Order/OrderEntity.dart';
import '../../../../Base/AppError/AppError.dart';
import '../../../../Managers/Places/Decodables/PlaceList/PlaceListDecodable.dart';
import '../../../Data/Decodables/DeliveryAddress/DeliveryAddressDecodable.dart';
import '../../../Data/Decodables/PaymentMethods/PaymentMethodsDecodable.dart';
import '../../../Data/Repositories/Orders/OrdersRepository.dart';

abstract class OrderUserCase {
  Future<OrderEntity> createOrder({ required OrderEntity order });
  Future<List<OrderEntity>> getOrders({ required String localId });
}

class DefaultOrderUserCase extends OrderUserCase {
  final OrderRepository _repository;

  DefaultOrderUserCase({ OrderRepository? repository })
      : _repository = repository ?? DefaultOrderRepository();

  @override
  Future<OrderEntity> createOrder({ required OrderEntity order }) async {
     // TODO: Here we will put the logic to make the payment using the corresponding payment gateway.
     try {
       order.status = OrderStatus.confirmed.toString();
       final response = await _repository.createOrder(order: _mapToOrderDecodable(order: order));
       return OrderEntity.fromJson(response.toMap());
     } on Failure catch (f) {
       return Future.error(f.error);
     }
  }

  @override
  Future<List<OrderEntity>> getOrders({ required String localId }) async {
    try {
      final response = await _repository.getOrders(localId: localId);
      return response.orders.map((order) => OrderEntity.fromJson(order.toMap())).toList();
    } on Failure catch (f) {
      return Future.error(f.error);
    }
  }

  OrderDecodable _mapToOrderDecodable({ required OrderEntity order }) {
    return OrderDecodable(orderId: order.orderId,
                          place: PlaceDetailDecodable.fromMap(order.place.toMap()),
                          userId: order.userId,
                          totalAmount: order.totalAmount,
                          totalAmountToPay: order.totalAmountToPay,
                          deliveryFee: order.deliveryFee,
                          fee: order.fee,
                          needCutlery: order.needCutlery,
                          status: order.status,
                          deliveryAddress: DeliveryAddressDecodable.fromMap(order.deliveryAddress.toMap()),
                          paymentMethod: PaymentMethodDecodable.fromMap(order.paymentMethod.toMap()),
                          products: order.products.map((value) => PlaceProductDecodable.fromJson(value.toMap())).toList(),
                          deliveryTime: order.deliveryTime,
                          deliveryNotes: order.deliveryNotes,
                          courierTip: order.courierTip);
  }
}