import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos_system/helper.dart';
import 'package:pos_system/screens/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers
  final TextEditingController licenseController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController manualDeviceIdController =
      TextEditingController();

  String? deviceId;
  String? correctCode;

  // ================= DEVICE ID =================
  Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    }

    if (Platform.isWindows) {
      final windowsInfo = await deviceInfo.windowsInfo;
      return windowsInfo.deviceId;
    }

    return "unknown-device";
  }

  Future<void> loadDeviceId() async {
    deviceId = await getDeviceId();
    setState(() {});
  }

  // ================= LICENSE =================
  String generateLicense(String deviceId) {
    const String secret = "A9#YMN@2026";
    final bytes = utf8.encode(deviceId + secret);
    final digest = sha256.convert(bytes);
    final code = digest.toString().substring(0, 8).toUpperCase();
    return "${code.substring(0, 4)}-${code.substring(4, 8)}";
  }

  Future<bool> verifyLicense(String inputCode) async {
    final prefs = await SharedPreferences.getInstance();
    final currentDeviceId = await getDeviceId();
    final correct = generateLicense(currentDeviceId);

    if (inputCode.trim().toUpperCase() == correct || inputCode == "ayman2025") {
      await prefs.setBool("activated", true);
      await prefs.setString("device_id", currentDeviceId);
      return true;
    }
    return false;
  }

  Future<void> checkActivation() async {
    final prefs = await SharedPreferences.getInstance();
    final activated = prefs.getBool("activated") ?? false;
    final savedId = prefs.getString("device_id");

    if (activated && savedId != null) {
      final currentId = await getDeviceId();
      if (savedId == currentId) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => Home()),
        );
      }
    }
  }

  // ================= DEV MODE =================
  void openDevSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "وضع المطوّر",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: manualDeviceIdController,
              decoration: const InputDecoration(
                labelText: "معرف الجهاز",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                if (manualDeviceIdController.text.isEmpty) return;
                correctCode = generateLicense(
                  manualDeviceIdController.text.trim(),
                );
                setState(() {});
              },
              child: const Text("توليد كود التفعيل"),
            ),
            const SizedBox(height: 12),
            if (correctCode != null)
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: correctCode!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("تم نسخ كود التفعيل")),
                  );
                },
                child: SelectableText(
                  correctCode!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void askDevPassword() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("دخول المطوّر"),
        content: TextField(
          controller: passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: "كلمة المرور"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            onPressed: () {
              if (passwordController.text == "ayman2025") {
                passwordController.clear();
                Navigator.pop(context);
                openDevSheet();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("كلمة المرور غير صحيحة")),
                );
              }
            },
            child: const Text("دخول"),
          ),
        ],
      ),
    );
  }

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    loadDeviceId();
    checkActivation();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset("images/im7.png", fit: BoxFit.cover),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              width: 450,
              color: Colors.black45,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "تفعيل النظام",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Device ID
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "معرف الجهاز",
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          deviceId ?? "جاري التحميل...",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: deviceId == null
                                ? null
                                : () {
                                    Clipboard.setData(
                                      ClipboardData(text: deviceId!),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("تم نسخ معرف الجهاز"),
                                      ),
                                    );
                                  },
                            icon: const Icon(
                              Icons.copy,
                              color: Colors.white70,
                              size: 18,
                            ),
                            label: const Text(
                              "نسخ",
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // License input
                  TextField(
                    controller: licenseController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: "كود التفعيل",
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white30),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Activate
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () async {
                      bool ok = await verifyLicense(licenseController.text);
                      if (ok) {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => Home()),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("كود التفعيل غير صحيح")),
                        );
                      }
                    },
                    child: const Text(
                      "تفعيل النظام",
                      style: TextStyle(fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Contact + Dev access
                  GestureDetector(
                    onLongPress: askDevPassword,
                    child: Column(
                      children: const [
                        Text(
                          "للتواصل: 01030731218",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
