abstract class OrderTrackingState {
  const OrderTrackingState();
}

class OrderTrackingInitial extends OrderTrackingState {
  const OrderTrackingInitial();
}

class OrderTrackingCancelling extends OrderTrackingState {
  const OrderTrackingCancelling();
}

class OrderTrackingCancelSuccess extends OrderTrackingState {
  const OrderTrackingCancelSuccess();
}

class OrderTrackingError extends OrderTrackingState {
  final String message;
  const OrderTrackingError(this.message);
}
