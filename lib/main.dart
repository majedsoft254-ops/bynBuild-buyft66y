import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MajedAdslApp());

const Color navy = Color(0xFF07111F);
const Color panel = Color(0xFF0D1B2D);
const Color cyan = Color(0xFF20D8F5);
const Color blue = Color(0xFF287BFF);
const Color muted = Color(0xFF91A9BF);

class MajedAdslApp extends StatefulWidget {
  const MajedAdslApp({super.key});
  @override
  State<MajedAdslApp> createState() => _MajedAdslAppState();
}

class _MajedAdslAppState extends State<MajedAdslApp> {
  bool isArabic = true;
  bool isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MAJED ADSL CONTROL',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF1F6FC),
        colorScheme: ColorScheme.fromSeed(seedColor: blue, brightness: Brightness.light),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(seedColor: cyan, brightness: Brightness.dark, surface: panel),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: HomePage(
        isArabic: isArabic,
        isDarkMode: isDarkMode,
        onLanguageChanged: (value) => setState(() => isArabic = value),
        onThemeChanged: (value) => setState(() => isDarkMode = value),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final ValueChanged<bool> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  const HomePage({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.onLanguageChanged,
    required this.onThemeChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  int selectedAdminSection = 0;
  final ipController = TextEditingController(text: '192.168.1.1');
  String selectedBrand = 'TP-Link';
  String status = 'جاهز — اتصل بشبكة المودم أولاً';

  bool get ar => widget.isArabic;
  String tr(String a, String e) => ar ? a : e;

  final List<String> brands = [
    'TP-Link', 'ZTE', 'Huawei', 'D-Link', 'Tenda',
    'Netgear', 'ASUS', 'MikroTik', 'Other'
  ];

  @override
  void dispose() {
    ipController.dispose();
    super.dispose();
  }

  Future<void> openRouter() async {
    var host = ipController.text.trim();
    if (host.isEmpty) host = '192.168.1.1';
    if (!host.startsWith('http://') && !host.startsWith('https://')) {
      host = 'http://$host';
    }
    final uri = Uri.tryParse(host);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
      setState(() => status = tr('عنوان المودم غير صحيح', 'Invalid router address'));
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RouterAdminPage(initialUrl: uri, isArabic: ar, brand: selectedBrand),
    ));
    if (mounted) setState(() => status = tr(
      'لوحة الإدارة مدمجة داخل التطبيق', 'Router admin panel is embedded in the app'));
  }

  Future<void> openLink(String value) async {
    final uri = Uri.parse(value);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: Text(title, style: const TextStyle(color: cyan)),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('إغلاق', 'Close')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              openRouter();
            },
            child: Text(tr('فتح لوحة المودم', 'Open router admin')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _adminPage(),
      _supportPage(),
      _aboutPage(),
    ];
    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: widget.isDarkMode ? const Color(0xFF0A1A2C) : const Color(0xFFE5EEF8),
          foregroundColor: widget.isDarkMode ? Colors.white : const Color(0xFF10243A),
          title: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset('assets/app_icon.png', width: 34, height: 34, fit: BoxFit.cover)),
            const SizedBox(width: 9),
            const Text(
            'MAJED ADSL CONTROL',
            style: TextStyle(
              color: cyan,
              fontWeight: FontWeight.w900,
              fontSize: 17,
              letterSpacing: .4,
            ),
            ),
          ]),
          actions: [
            IconButton(
              tooltip: tr('تبديل الوضع الداكن والفاتح', 'Toggle dark/light mode'),
              onPressed: () => widget.onThemeChanged(!widget.isDarkMode),
              icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode, color: cyan),
            ),
            PopupMenuButton<String>(
              tooltip: tr('إعدادات التطبيق', 'App settings'),
              icon: const Icon(Icons.tune, color: cyan),
              onSelected: (value) {
                if (value == 'language') widget.onLanguageChanged(!ar);
                if (value == 'theme') widget.onThemeChanged(!widget.isDarkMode);
                if (value == 'home') setState(() => selectedTab = 0);
                if (value == 'admin') setState(() => selectedTab = 1);
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'theme', child: Text(tr(widget.isDarkMode ? 'تفعيل الوضع الفاتح' : 'تفعيل الوضع الداكن', widget.isDarkMode ? 'Enable light mode' : 'Enable dark mode'))),
                PopupMenuItem(value: 'language', child: Text(tr('تغيير اللغة إلى English', 'Change language to Arabic'))),
                PopupMenuItem(value: 'home', child: Text(tr('الصفحة الرئيسية', 'Home page'))),
                PopupMenuItem(value: 'admin', child: Text(tr('لوحة التحكم', 'Control panel'))),
              ],
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/app_background.png', fit: BoxFit.cover),
            Container(color: widget.isDarkMode ? navy.withValues(alpha: .78) : const Color(0xFFEAF3FF).withValues(alpha: .86)),
            SafeArea(child: pages[selectedTab]),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: widget.isDarkMode ? const Color(0xFF0A1A2C) : const Color(0xFFE5EEF8),
          indicatorColor: cyan.withValues(alpha: .22),
          selectedIndex: selectedTab,
          onDestinationSelected: (i) => setState(() => selectedTab = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard, color: cyan),
              label: tr('الرئيسية', 'Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: const Icon(Icons.admin_panel_settings, color: cyan),
              label: tr('الإدارة', 'Admin'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.support_agent),
              selectedIcon: const Icon(Icons.support_agent, color: cyan),
              label: tr('الدعم', 'Support'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.info_outline),
              selectedIcon: const Icon(Icons.info, color: cyan),
              label: tr('حول البرنامج', 'About'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboard() {
    final sections = <({IconData icon, String ar, String en, String arSub, String enSub, Color color})>[
      (icon: Icons.wifi, ar: 'إعدادات Wi-Fi', en: 'Wi-Fi Settings', arSub: 'اسم الشبكة وكلمة المرور والقناة', enSub: 'SSID, password and channel', color: blue),
      (icon: Icons.cable, ar: 'حالة DSL', en: 'DSL Status', arSub: 'حالة الخط والمزامنة', enSub: 'Line and sync status', color: Color(0xFF08A6C2)),
      (icon: Icons.devices, ar: 'الأجهزة المتصلة', en: 'Connected Devices', arSub: 'الأجهزة والعملاء المتصلون', enSub: 'Connected clients and devices', color: Color(0xFF7777F5)),
      (icon: Icons.shield_outlined, ar: 'الأمان والحظر', en: 'Security & Blocking', arSub: 'الحماية والتحكم بالوصول', enSub: 'Security and access control', color: Color(0xFFB06AE8)),
      (icon: Icons.settings_ethernet, ar: 'الشبكة و LAN', en: 'Network & LAN', arSub: 'DHCP وDNS وIP', enSub: 'DHCP, DNS and IP settings', color: Color(0xFFE0A04A)),
      (icon: Icons.restart_alt, ar: 'إعادة التشغيل', en: 'Reboot Router', arSub: 'إعادة تشغيل آمنة من المودم', enSub: 'Restart using router controls', color: Color(0xFF36C99A)),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF10345A), Color(0xFF0B1B31)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cyan.withValues(alpha: .45)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: cyan.withValues(alpha: .14), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.router, color: cyan, size: 29)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('MAJED ADSL CONTROL', style: TextStyle(color: cyan, fontSize: 17, fontWeight: FontWeight.w900)),
                Text(tr('مركز إدارة الشبكة المنزلية', 'HOME NETWORK CONTROL CENTER'), style: const TextStyle(color: muted, fontSize: 10, letterSpacing: .6)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF36C99A).withValues(alpha: .14), borderRadius: BorderRadius.circular(20)), child: Text(tr('جاهز', 'READY'), style: const TextStyle(color: Color(0xFF36C99A), fontSize: 10, fontWeight: FontWeight.bold))),
            ]),
            const SizedBox(height: 17),
            Text(tr('تحكم أسهل. رؤية أوضح. شبكة أكثر أماناً.', 'Simpler control. Clearer insights. A safer network.'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            Text(tr('اختر قسماً لعرض أدواته داخل التطبيق.', 'Choose a section to view its tools inside the app.'), style: const TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => setState(() => selectedTab = 1), icon: const Icon(Icons.tune), label: Text(tr('فتح لوحة الإدارة', 'OPEN CONTROL PANEL')), style: FilledButton.styleFrom(backgroundColor: blue, minimumSize: const Size.fromHeight(46)))),
          ]),
        ),
        const SizedBox(height: 20),
        Row(children: [Text(tr('أقسام التحكم', 'CONTROL MODULES'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)), const Spacer(), Text('06 ${tr('أقسام', 'MODULES')}', style: const TextStyle(color: muted, fontSize: 10))]),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sections.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 11, crossAxisSpacing: 11, childAspectRatio: 1.13),
          itemBuilder: (context, index) {
            final item = sections[index];
            return _moduleCard(item.icon, tr(item.ar, item.en), tr(item.arSub, item.enSub), item.color, () {
              setState(() { selectedAdminSection = index; selectedTab = 1; });
            });
          },
        ),
        const SizedBox(height: 17),
        _routerPanel(),
        const SizedBox(height: 12),
        Text(tr('مهم: تعرض هذه الأقسام واجهة منظمة داخل التطبيق، أما تغيير إعدادات المودم فعلياً فيتم من واجهته الرسمية ويتوقف على الشركة والموديل وصلاحيات المدير.', 'These modules provide an organized in-app interface. Actual router changes are made through its official admin page and depend on brand, model and administrator permissions.'), textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 10)),
      ],
    );
  }

  Widget _moduleCard(IconData icon, String title, String subtitle, Color accent, VoidCallback onTap) {
    return Material(
      color: panel,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), border: Border.all(color: accent.withValues(alpha: .55))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [Container(width: 43, height: 43, decoration: BoxDecoration(color: accent.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: accent, size: 24)), const Spacer(), Icon(Icons.arrow_outward, color: accent, size: 17)]),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)), const SizedBox(height: 4), Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: muted, fontSize: 10, height: 1.3))]),
          ]),
        ),
      ),
    );
  }

  Widget _adminPage() {
    final sections = <({IconData icon, String ar, String en, String detailAr, String detailEn, Color color})>[
      (icon: Icons.wifi, ar: 'الواي فاي', en: 'Wi-Fi', detailAr: 'إدارة اسم الشبكة (SSID) وكلمة المرور ونوع الحماية والقناة، إذا كان المودم يوفر هذه الخيارات.', detailEn: 'Manage SSID, password, security mode and channel when supported by your router.', color: blue),
      (icon: Icons.cable, ar: 'DSL', en: 'DSL', detailAr: 'مراجعة حالة اتصال DSL ومعلومات المزامنة وجودة الخط المتاحة في صفحة المودم.', detailEn: 'Review DSL connection state, sync information and available line statistics.', color: Color(0xFF08A6C2)),
      (icon: Icons.devices, ar: 'الأجهزة', en: 'Devices', detailAr: 'عرض قائمة الأجهزة المتصلة وعناوين IP وMAC من قائمة العملاء في المودم.', detailEn: 'View connected clients and their IP and MAC addresses from the router client list.', color: Color(0xFF7777F5)),
      (icon: Icons.shield_outlined, ar: 'الحماية', en: 'Security', detailAr: 'الوصول إلى إعدادات كلمة مرور Wi-Fi والتحكم بالوصول والجدار الناري حسب دعم الجهاز.', detailEn: 'Open Wi-Fi security, access control and firewall options supported by the device.', color: Color(0xFFB06AE8)),
      (icon: Icons.lan, ar: 'LAN / DHCP', en: 'LAN / DHCP', detailAr: 'مراجعة عنوان LAN وخادم DHCP وإعدادات DNS من لوحة المودم.', detailEn: 'Review LAN address, DHCP server and DNS settings in the router panel.', color: Color(0xFFE0A04A)),
      (icon: Icons.restart_alt, ar: 'إعادة التشغيل', en: 'Reboot', detailAr: 'استخدم خيار إعادة التشغيل الرسمي داخل لوحة المودم. قد ينقطع اتصالك مؤقتاً.', detailEn: 'Use the official reboot option in the router panel. Your connection may briefly drop.', color: Color(0xFF36C99A)),
    ];
    final selected = sections[selectedAdminSection];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      Row(children: [const Icon(Icons.admin_panel_settings, color: cyan, size: 30), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(tr('مركز الإدارة', 'ADMIN CONTROL CENTER'), style: const TextStyle(color: cyan, fontWeight: FontWeight.w900, fontSize: 18)), Text(tr('اختر التبويب المطلوب لإدارة المودم', 'Select a module to manage your router'), style: const TextStyle(color: muted, fontSize: 11))]))]),
      const SizedBox(height: 16),
      _routerPanel(),
      const SizedBox(height: 18),
      Text(tr('التبويبات', 'CONTROL TABS'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: List.generate(sections.length, (i) {
        final item = sections[i];
        return ChoiceChip(avatar: Icon(item.icon, size: 17, color: selectedAdminSection == i ? navy : item.color), label: Text(tr(item.ar, item.en)), selected: selectedAdminSection == i, selectedColor: cyan, backgroundColor: panel, labelStyle: TextStyle(color: selectedAdminSection == i ? navy : Colors.white, fontWeight: FontWeight.bold, fontSize: 11), side: BorderSide(color: item.color.withValues(alpha: .5)), onSelected: (_) => setState(() => selectedAdminSection = i));
      })),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected.color.withValues(alpha: .65))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: selected.color.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)), child: Icon(selected.icon, color: selected.color, size: 27)), const SizedBox(width: 12), Expanded(child: Text(tr(selected.ar, selected.en), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)))]),
        const SizedBox(height: 14),
        Text(tr(selected.detailAr, selected.detailEn), style: const TextStyle(color: muted, height: 1.6, fontSize: 12)),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: openRouter, icon: const Icon(Icons.open_in_browser), label: Text(tr('فتح إعدادات هذا القسم في المودم', 'OPEN THIS SECTION IN ROUTER')), style: FilledButton.styleFrom(backgroundColor: blue, minimumSize: const Size.fromHeight(48)))),
      ])),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: const Color(0xFF18283A), borderRadius: BorderRadius.circular(14)), child: Text(tr('تنبيه: التبويبات والأزرار واجهة موحدة من MAJED ADSL CONTROL. لا يمكن تنفيذ كل أمر مباشرة لجميع المودمات؛ بعض الإعدادات ستفتح صفحة الشركة الأصلية داخل التطبيق وتتطلب تسجيل دخول المدير.', 'Notice: The tabs and buttons are the unified MAJED ADSL CONTROL interface. Direct commands are not universal; some settings open the manufacturer page inside the app and require administrator sign-in.'), style: const TextStyle(color: muted, fontSize: 11, height: 1.5))),
    ]);
  }

  Widget _routerPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1C4663)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('اتصال المودم', 'ROUTER CONNECTION'),
              style: const TextStyle(color: cyan, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Text(tr('عنوان لوحة المودم (IP)', 'Router admin address (IP)'),
              style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 7),
          TextField(
            controller: ipController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: '192.168.1.1',
              filled: true,
              fillColor: navy,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedBrand,
            dropdownColor: panel,
            decoration: InputDecoration(
              labelText: tr('الشركة المصنعة', 'Router brand'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: brands.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
            onChanged: (v) => setState(() => selectedBrand = v ?? selectedBrand),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: openRouter,
            icon: const Icon(Icons.open_in_new),
            label: Text(tr('فتح لوحة المودم', 'OPEN ROUTER PANEL')),
            style: FilledButton.styleFrom(
              backgroundColor: blue,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 8),
          Text(status, style: const TextStyle(color: muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _feature(IconData icon, String title, String subtitle, Color accent, VoidCallback tap) {
    return Card(
      color: panel,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: accent.withValues(alpha: .55)),
      ),
      margin: const EdgeInsets.only(bottom: 11),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: accent),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
        trailing: const Icon(Icons.arrow_forward_ios, color: cyan, size: 16),
        onTap: tap,
      ),
    );
  }

  Widget _supportPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.support_agent, color: cyan, size: 76),
        const SizedBox(height: 12),
        Text(tr('فريق الدعم الفني', 'TECHNICAL SUPPORT'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(tr('يسعدنا مساعدتك في إعداد البرنامج وربط المودم.',
            'We are happy to help with app setup and router connection.'),
            textAlign: TextAlign.center, style: const TextStyle(color: muted)),
        const SizedBox(height: 26),
        _supportButton(Icons.chat, 'WhatsApp', const Color(0xFF168B61),
            () => openLink('https://wa.me/967783857897')),
        _supportButton(Icons.send, 'Telegram', const Color(0xFF168CCB),
            () => openLink('https://t.me/+967783857897')),
        _supportButton(Icons.phone, tr('اتصال هاتفي', 'Phone call'), const Color(0xFF34465B),
            () => showInfo(tr('الاتصال الهاتفي', 'Phone call'),
                tr('سيتم فتح تطبيق الاتصال. إخفاء رقم المتصل يعتمد على شركة الاتصالات وإعدادات هاتفك ولا يمكن للتطبيق ضمان إخفائه.',
                    'The phone app will open. Caller ID hiding depends on your carrier and phone settings; this app cannot guarantee it.'))),
      ],
    );
  }

  Widget _supportButton(IconData icon, String label, Color color, VoidCallback action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FilledButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size.fromHeight(52),
        ),
      ),
    );
  }

  Widget _aboutPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.router, color: cyan, size: 88),
            const SizedBox(height: 18),
            const Text('MAJED ADSL CONTROL',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: cyan)),
            const SizedBox(height: 10),
            Text(tr('إصدار 1.0.0', 'Version 1.0.0'),
                style: const TextStyle(color: muted)),
            const SizedBox(height: 20),
            Text(tr('مطور البرنامج', 'DEVELOPER'),
                style: const TextStyle(color: muted)),
            const Text('ماجد برهوت  |  Majed Barhout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            SwitchListTile(
              value: widget.isDarkMode,
              activeColor: cyan,
              title: Text(tr('الوضع الداكن', 'Dark mode')),
              subtitle: Text(tr('تغيير مظهر التطبيق', 'Change the app appearance')),
              onChanged: widget.onThemeChanged,
            ),
            ListTile(
              leading: const Icon(Icons.language, color: cyan),
              title: Text(tr('لغة التطبيق', 'App language')),
              subtitle: Text(ar ? 'العربية' : 'English'),
              trailing: const Icon(Icons.swap_horiz, color: cyan),
              onTap: () => widget.onLanguageChanged(!ar),
            ),
            const SizedBox(height: 10),
            const Text('© MAJED SOFT',
                style: TextStyle(color: cyan, letterSpacing: 2)),
          ],
        ),
      ),
    );
  }
}


class RouterAdminPage extends StatefulWidget {
  final Uri initialUrl;
  final bool isArabic;
  final String brand;
  const RouterAdminPage({super.key, required this.initialUrl, required this.isArabic, required this.brand});
  @override
  State<RouterAdminPage> createState() => _RouterAdminPageState();
}

class _RouterAdminPageState extends State<RouterAdminPage> {
  late final WebViewController controller;
  int progress = 0;
  String? pageError;
  String tr(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(navy)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) { if (mounted) setState(() => progress = value); },
        onPageFinished: (_) { if (mounted) setState(() { progress = 100; pageError = null; }); },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) setState(() => pageError = error.description);
        },
      ))
      ..loadRequest(widget.initialUrl);
  }

  Future<void> _back() async {
    if (await controller.canGoBack()) { await controller.goBack(); }
    else if (mounted) { Navigator.of(context).maybePop(); }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1A2C), foregroundColor: cyan,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('لوحة إدارة المودم', 'ROUTER ADMIN'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          Text(widget.brand, style: const TextStyle(color: muted, fontSize: 10)),
        ]),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () { setState(() { progress = 0; pageError = null; }); controller.reload(); })],
        bottom: progress < 100 ? PreferredSize(preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(value: progress / 100, minHeight: 3, backgroundColor: panel, color: cyan)) : null,
      ),
      body: Column(children: [
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), color: panel,
          child: Text(widget.initialUrl.toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 11))),
        if (pageError != null) Container(width: double.infinity, padding: const EdgeInsets.all(12), color: const Color(0xFF3A1D2A),
          child: Text('${tr('تعذر تحميل صفحة المودم: ', 'Could not load router page: ')}$pageError', style: const TextStyle(color: Colors.white))),
        Expanded(child: WebViewWidget(controller: controller)),
      ]),
    ),
  );
}
