import 'package:material_ui/material_ui.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Privacy policy')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Text(
            'Ledger by BuildMyApp',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text('Last updated: 29 November 2026'),
          SizedBox(height: 20),
          _PolicySection(
            'Who operates Ledger',
            'Ledger is operated by BuildMyApp. For privacy questions or data requests, email gawiethirion0812@gmail.com.',
          ),
          _PolicySection(
            'Information Ledger handles',
            'When you create an account, Ledger handles your email address and an account identifier. Your budget data may include income and expense plans, savings goals, transactions, descriptions, and names you give to budget items. If you contact support, we receive the information you choose to include in your message.',
          ),
          _PolicySection(
            'How information is used',
            'Ledger uses account and budget information to sign you in, save and sync your budget to your account, and provide requested support. You can also import or export a JSON backup and share files using your device’s sharing features. Ledger stores your sign-in session, appearance preference and other local app preferences on your device.',
          ),
          _PolicySection(
            'Service providers and device features',
            'Ledger uses Supabase for account authentication and cloud storage. Supabase processes information needed to provide those services. Your device’s operating system handles files you export and any sharing destination you choose. The app does not connect to bank accounts or access bank login credentials. The current app does not include advertising or analytics SDKs.',
          ),
          _PolicySection(
            'Technical information and security',
            'The app and its service providers may process technical information such as IP address, device or connection details, and service logs to operate and protect their services. Ledger uses HTTPS for network connections and relies on its service providers’ security controls. No internet service can guarantee complete security.',
          ),
          _PolicySection(
            'Retention and deletion requests',
            'Cloud budget data is kept while your account is active. To request deletion of your account and associated cloud data, email us from the address on your Ledger account so we can verify the request. Service-provider backups and technical logs are retained according to the provider’s configured retention settings.',
          ),
          _PolicySection(
            'Contact',
            'For privacy questions or to request access to or deletion of your information, contact BuildMyApp at:',
          ),
          SelectableText('gawiethirion0812@gmail.com'),
        ],
      ),
    ),
  );
}

class _PolicySection extends StatelessWidget {
  const _PolicySection(this.title, this.body);
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(body),
      ],
    ),
  );
}
