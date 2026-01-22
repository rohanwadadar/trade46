import 'package:flutter/material.dart';

// --- MAIN SCREEN (Called by profile.dart) ---
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Notification Settings', 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _buildCategoryTile(context, "Push Notifications", Icons.notifications_none, const PushNotificationsScreen()),
          const Divider(height: 1),
          _buildCategoryTile(context, "Email Notifications", Icons.mail_outline, const EmailNotificationsScreen()),
          const Divider(height: 1),
          _buildCategoryTile(context, "SMS Notifications", Icons.sms_outlined, const SmsNotificationsScreen()),
          const Divider(height: 1),
          _buildCategoryTile(context, "Promotions", Icons.local_offer_outlined, const PromotionsScreen()),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(BuildContext context, String title, IconData icon, Widget screen) {
    return ListTile(
      leading: Icon(icon, color: const Color.fromARGB(255, 114, 70, 192)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => screen)),
    );
  }
}

// --- EMAIL NOTIFICATIONS SCREEN ---
class EmailNotificationsScreen extends StatefulWidget {
  const EmailNotificationsScreen({super.key});
  @override
  _EmailNotificationsScreenState createState() => _EmailNotificationsScreenState();
}

class _EmailNotificationsScreenState extends State<EmailNotificationsScreen> {
  bool bankActivity = true;
  bool investorUpdates = false;
  bool orderStatus = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Email Notifications')),
      body: ListView(
        children: [
          const SectionHeader(title: "My account"),
          ToggleTile(title: "Bank activity", value: bankActivity, onChanged: (v) => setState(() => bankActivity = v)),
          
          const SectionHeader(title: "My holdings"),
          ToggleTile(title: "Investor updates", value: investorUpdates, onChanged: (v) => setState(() => investorUpdates = v)),
          const Divider(height: 1, indent: 16),
          ToggleTile(title: "Order status", value: orderStatus, onChanged: (v) => setState(() => orderStatus = v)),
          
          const SectionHeader(title: "IPOs"),
          const ToggleTile(title: "IPO Access", value: true, onChanged: null), // Fixed the null error here
        ],
      ),
    );
  }
}

// --- PUSH NOTIFICATIONS SCREEN ---
class PushNotificationsScreen extends StatefulWidget {
  const PushNotificationsScreen({super.key});
  @override
  _PushNotificationsScreenState createState() => _PushNotificationsScreenState();
}

class _PushNotificationsScreenState extends State<PushNotificationsScreen> {
  bool bankActivity = true;
  bool investorUpdates = true;
  bool orderStatus = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Push Notifications')),
      body: ListView(
        children: [
          const SectionHeader(title: "My account"),
          ToggleTile(title: "Bank activity", value: bankActivity, onChanged: (v) => setState(() => bankActivity = v)),
          
          const SectionHeader(title: "My holdings"),
          const NavTile(title: "Stock price movements", subtitle: "Enabled"),
          const Divider(height: 1, indent: 16),
          ToggleTile(title: "Investor updates", value: investorUpdates, onChanged: (v) => setState(() => investorUpdates = v)),
          const Divider(height: 1, indent: 16),
          ToggleTile(title: "Order status", value: orderStatus, onChanged: (v) => setState(() => orderStatus = v)),
          
          const SectionHeader(title: "Watchlists"),
          const NavTile(title: "Price movements", subtitle: "5% change or more"),
        ],
      ),
    );
  }
}

// --- SMS NOTIFICATIONS SCREEN ---
class SmsNotificationsScreen extends StatefulWidget {
  const SmsNotificationsScreen({super.key});
  @override
  _SmsNotificationsScreenState createState() => _SmsNotificationsScreenState();
}

class _SmsNotificationsScreenState extends State<SmsNotificationsScreen> {
  bool otpAlerts = true;
  bool accountAlerts = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('SMS Notifications')),
      body: ListView(
        children: [
          const SectionHeader(title: "Security"),
          ToggleTile(title: "OTP Alerts", value: otpAlerts, onChanged: (v) => setState(() => otpAlerts = v)),
          const Divider(height: 1, indent: 16),
          ToggleTile(title: "Account Alerts", value: accountAlerts, onChanged: (v) => setState(() => accountAlerts = v)),
        ],
      ),
    );
  }
}

// --- PROMOTIONS SCREEN ---
class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});
  @override
  _PromotionsScreenState createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  bool specialOffers = false;
  bool discounts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Promotions')),
      body: ListView(
        children: [
          const SectionHeader(title: "Offers"),
          ToggleTile(title: "Special Offers", value: specialOffers, onChanged: (v) => setState(() => specialOffers = v)),
          const Divider(height: 1, indent: 16),
          ToggleTile(title: "Discount Alerts", value: discounts, onChanged: (v) => setState(() => discounts = v)),
        ],
      ),
    );
  }
}

// --- DESIGN HELPER COMPONENTS ---

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(width: 4),
          const Icon(Icons.info_outline, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}

class NavTile extends StatelessWidget {
  final String title;
  final String subtitle;
  const NavTile({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 15, color: Colors.black)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: () {},
    );
  }
}

class ToggleTile extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged; // Fixed: Made nullable to allow 'null' values

  const ToggleTile({super.key, required this.title, required this.value, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 15, color: Colors.black)),
      value: value,
      onChanged: onChanged,
      activeColor: const Color.fromARGB(255, 114, 70, 192),
    );
  }
}