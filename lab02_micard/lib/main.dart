import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const profileName = 'Thao Vy';
const profileRole = 'FLUTTER DEVELOPER';
const profilePhone = '+84 900 000 000';
const profileEmail = 'vyhnt.23it@vku.udn.vn';

const cardBackground = Color(0xFFFF5722);
const contactInk = Color(0xFF9B2E0A);

void main() {
  runApp(const MiCardApp());
}

class MiCardApp extends StatelessWidget {
  const MiCardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'MiCard',
      debugShowCheckedModeBanner: false,
      home: ProfileCardPage(),
    );
  }
}

class ProfileCardPage extends StatelessWidget {
  const ProfileCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cardBackground,
      appBar: AppBar(
        toolbarHeight: 0,
        automaticallyImplyLeading: false,
        backgroundColor: cardBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            // Căn giữa khi đủ chỗ và cho cuộn khi màn hình thấp.
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ClipOval(
                              child: Image.asset(
                                'images/avatar.png',
                                width: 104,
                                height: 104,
                                fit: BoxFit.cover,
                                semanticLabel: 'Ảnh đại diện minh họa',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            profileName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Pacifico',
                              color: Colors.white,
                              fontSize: 38,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            profileRole,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Source Sans 3',
                              color: Colors.white,
                              fontSize: 16,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 26),
                          const ContactCard(
                            icon: CupertinoIcons.phone_fill,
                            label: 'Số điện thoại',
                            value: profilePhone,
                          ),
                          const SizedBox(height: 12),
                          const ContactCard(
                            icon: CupertinoIcons.mail_solid,
                            label: 'Email',
                            value: profileEmail,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        minTileHeight: 56,
        minVerticalPadding: 12,
        minLeadingWidth: 22,
        horizontalTitleGap: 12,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Icon(
          icon,
          size: 22,
          color: const Color(0xFFDA3D10),
          semanticLabel: label,
        ),
        title: Text(
          value,
          style: const TextStyle(
            fontFamily: 'Source Sans 3',
            fontSize: 18,
            color: contactInk,
          ),
        ),
      ),
    );
  }
}
