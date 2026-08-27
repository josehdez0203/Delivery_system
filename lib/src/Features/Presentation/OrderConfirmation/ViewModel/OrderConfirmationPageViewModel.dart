import '../../../Domain/Entities/Order/OrderEntity.dart';
import '../../../Domain/UseCases/OrderUserCase/OrderUserCase.dart';

abstract class OrderConfirmationPageViewModel {
  Future<OrderEntity> createOrder({ required OrderEntity order });
}

class DefaultOrderConfirmationPageViewModel extends OrderConfirmationPageViewModel {

  final OrderUserCase _orderUserCase;

  DefaultOrderConfirmationPageViewModel({ OrderUserCase? orderUserCase })
      : _orderUserCase = orderUserCase ?? DefaultOrderUserCase();

  @override
  Future<OrderEntity> createOrder({ required OrderEntity order }) {
     return _orderUserCase.createOrder(order: order);
  }
}