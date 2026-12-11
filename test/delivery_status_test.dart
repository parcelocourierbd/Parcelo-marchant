import 'package:flutter_test/flutter_test.dart';
import 'package:percelo_merchant/Merchant/Deliveries/delivery_status.dart';

void main() {
  test('status titles are grouped into the right tabs', () {
    expect(DeliveryStatus.groupOf('Delivered'), DeliveryGroup.completed);
    expect(DeliveryStatus.groupOf('Partial delivered'), DeliveryGroup.completed);
    expect(DeliveryStatus.groupOf('At Delivery HUB'), DeliveryGroup.active);
    expect(DeliveryStatus.groupOf('Assigned for delivery'), DeliveryGroup.active);
    expect(DeliveryStatus.groupOf('Out for delivery'), DeliveryGroup.active);
    expect(DeliveryStatus.groupOf('Cancelled'), DeliveryGroup.cancelled);
    expect(DeliveryStatus.groupOf('Returned to merchant'), DeliveryGroup.returned);
    expect(DeliveryStatus.groupOf('Hold'), DeliveryGroup.risky);
    expect(DeliveryStatus.groupOf('Return pending'), DeliveryGroup.risky);
    expect(DeliveryStatus.groupOf('In transit'), DeliveryGroup.active);
    expect(DeliveryStatus.groupOf('No Entry'), DeliveryGroup.noEntry);
  });
}
