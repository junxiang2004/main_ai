import 'package:flutter/material.dart';

import '../shared/main_share.dart';

class AiInsightsPage extends StatefulWidget {
  const AiInsightsPage({super.key, required this.eventIds});
  final List<String> eventIds;
  @override
  State<AiInsightsPage> createState() => _AiInsightsPageState();
}

class _AiInsightsPageState extends State<AiInsightsPage> {
  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: SecondaryAppBar(title: 'AI insights'),
    body: Padding(
      padding: EdgeInsets.all(24),
      child: Text('AI is not connected yet.'),
    ),
  );
}
