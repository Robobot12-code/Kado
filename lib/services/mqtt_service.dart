import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  final client = MqttServerClient('broker.hivemq.com', 'kado_flutter_client');
  bool isConnected = false;

  Future<void> connect() async {
    if (isConnected) return;

    client.port = 1883;
    client.keepAlivePeriod = 20;

    try {
      await client.connect();
      isConnected = true;
    } catch (e) {
      isConnected = false;
    }
  }

  void disconnect() {
    client.disconnect();
    isConnected = false;
  }

  void sendQuiz(String message) {
    if (!isConnected) return;

    final builder = MqttClientPayloadBuilder();
    builder.addString(message);

    client.publishMessage(
      'kado/quiz',
      MqttQos.atLeastOnce,
      builder.payload!,
    );
  }
}
