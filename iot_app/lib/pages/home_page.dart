import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:iot_app/screens/dashboard_screen.dart';
import 'package:iot_app/screens/history_screen.dart';
import 'package:iot_app/screens/analytics_screen.dart';
import 'package:iot_app/pages/login_page.dart'; // ⚠️ Nhớ kiểm tra lại đường dẫn import file login_page.dart của bạn nhé

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const HistoryScreen(),
    const AnalyticsScreen(),
  ];

  // 🛠 HÀM XỬ LÝ ĐĂNG XUẤT TRIỆT ĐỂ
  Future<void> _handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Xóa sạch dữ liệu đăng nhập lưu trong máy

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Đã đăng xuất thành công!")),
    );

    // Đá người dùng về màn login và xóa sạch lịch sử stack màn hình cũ
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // ✨ THÊM APPBAR ĐỂ CHỨA NÚT ĐĂNG XUẤT ĐỒNG BỘ THEME IoT
      appBar: AppBar(
        title: const Text(
          "IoT SYSTEM", 
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.2)
        ),
        centerTitle: false, // Để tiêu đề bên trái nhìn sẽ chuyên nghiệp hơn
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF262A34) : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: isDark ? Colors.tealAccent[400] : Colors.redAccent),
            tooltip: 'Đăng xuất',
            onPressed: () {
              // Hiển thị hộp thoại xác nhận tránh bấm nhầm
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: isDark ? const Color(0xFF262A34) : Colors.white,
                  title: Text(
                    "Xác nhận đăng xuất", 
                    style: TextStyle(color: isDark ? Colors.white : Colors.black)
                  ),
                  content: Text(
                    "Bạn có chắc chắn muốn thoát tài khoản không?",
                    style: TextStyle(color: isDark ? Colors.grey[400] : Colors.black54)
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Hủy"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _handleLogout();
                      },
                      child: const Text("Đăng xuất", style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: isDark ? const Color(0xFF262A34) : Colors.white,
          selectedItemColor: Colors.tealAccent[400] ?? Colors.teal,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_customize_rounded),
              label: 'Control',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.show_chart_rounded),
              label: 'Chart',
            ),
          ],
        ),
      ),
    );
  }
}