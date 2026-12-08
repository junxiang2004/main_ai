import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shared/main_share.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});
  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  Future<void> submit() => context.read<AppStore>().signIn();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('HOLLYBIZ', style: TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 32),
          const Text('Sign in', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: submit,
              child: const Text('Sign in'),
            ),
          ),
        ],
      ),
    ),
  );
}

class MorePage extends StatefulWidget {
  const MorePage({super.key});
  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  void openFeature(String route) => Navigator.pushNamed(context, route);
  Future<void> signOut() => context.read<AppStore>().signOut();
  @override
  Widget build(BuildContext context) {
    const links = [
      ('Product costing', '/product-costing'),
      ('Event finances', '/event-finances'),
      ('Financial records', '/financial-records'),
      ('Performance', '/performance'),
      ('Compare events', '/compare-events'),
      ('AI insights', '/ai-insights'),
      ('Settings', '/settings'),
    ];
    return Scaffold(
      appBar: const SecondaryAppBar(title: 'More'),
      bottomNavigationBar: const MainNavigationBar(selectedIndex: 3),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          Text(context.watch<AppStore>().business.name),
          const SizedBox(height: 16),
          ...links.map(
            (link) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(link.$1),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => openFeature(link.$2),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: signOut,
              child: const Text('Sign out'),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  BusinessProfile readBusiness() => context.read<AppStore>().business;
  @override
  Widget build(BuildContext context) {
    final business = readBusiness();
    return Scaffold(
      appBar: const SecondaryAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          Text(business.name),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Currency'),
            trailing: Text(business.currencyCode),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Language'),
            trailing: Text('English'),
          ),
        ],
      ),
    );
  }
}

// Ling's dashboard is intentionally blank.
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: SecondaryAppBar(title: 'Home'),
    bottomNavigationBar: MainNavigationBar(selectedIndex: 0),
    body: SizedBox.expand(),
  );
}
