import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'features/gatherings/data/mobilelab_repository.dart';
import 'features/gatherings/presentation/app.dart';
import 'features/gatherings/presentation/gathering_store.dart';

void main() {
  const configured = String.fromEnvironment('MOBILELAB_URL');
  final endpoint = configured.isNotEmpty ? configured : 'http://10.0.2.2:4566';
  final repository =
      MobileLabGatheringRepository(endpoint: endpoint, client: http.Client());
  runApp(SharedTableApp(store: GatheringStore(repository), endpoint: endpoint));
}
