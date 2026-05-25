import 'package:flutter/material.dart';
import '../../services/auth_service.dart';

class UserManagePage extends StatefulWidget {
  const UserManagePage({Key? key}) : super(key: key);

  @override
  State<UserManagePage> createState() => _UserManagePageState();
}

class _UserManagePageState extends State<UserManagePage> {
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  // Hàm tải danh sách người dùng từ API backend
  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final data = await AuthService.getAllUsers();
    setState(() {
      _users = data;
      _isLoading = false;
    });
  }

  // Hàm xử lý khi nhấn nút Khóa / Mở khóa tài khoản
  Future<void> _toggleUserStatus(int id, String currentStatus) async {
    String nextStatus = (currentStatus == 'ACTIVE') ? 'LOCKED' : 'ACTIVE';
    String actionText = (nextStatus == 'LOCKED') ? 'Khóa' : 'Mở khóa';

    // Hiện hộp thoại xác nhận hành động
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("$actionText tài khoản"),
        content: Text("Bạn có chắc chắn muốn $actionText người dùng này không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(actionText, style: TextStyle(color: nextStatus == 'LOCKED' ? Colors.red : Colors.green))),
        ],
      ),
    );

    if (confirm == true) {
      bool isSuccess = await AuthService.updateUserStatus(id, nextStatus);
      if (isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${actionText} thành công!")));
        _fetchUsers(); // Tải lại danh sách sau khi update thành công
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thao tác thất bại! Vui lòng thử lại.")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý người dùng"),
        backgroundColor: Colors.indigo,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _users.isEmpty
              ? const Center(child: Text("Không có người dùng nào hệ thống.", style: TextStyle(fontSize: 16)))
              : RefreshIndicator(
                  onRefresh: _fetchUsers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      final int id = user['id'];
                      final String username = user['username'] ?? '';
                      final String fullName = user['fullName'] ?? 'Chưa cập nhật';
                      final String status = user['status'] ?? 'ACTIVE';
                      final String createdAt = user['createdAt'] != null 
                          ? user['createdAt'].toString().substring(0, 10) 
                          : 'Không rõ';

                      final bool isLocked = (status == 'LOCKED');

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("ID: $id", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                                  // Hiển thị nhãn Trạng thái sinh động
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: isLocked ? Colors.red[100] : Colors.green[100],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      isLocked ? "ĐÃ KHÓA" : "ĐANG HOẠT ĐỘNG",
                                      style: TextStyle(color: isLocked ? Colors.red[800] : Colors.green[800], fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  )
                                ],
                              ),
                              const Divider(),
                              const SizedBox(height: 4),
                              Text("Tài khoản: $username", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text("Họ và tên: $fullName", style: const TextStyle(fontSize: 15)),
                              const SizedBox(height: 6),
                              Text("Ngày tham gia: $createdAt", style: const TextStyle(fontSize: 14, color: Colors.black54)),
                              const SizedBox(height: 12),
                              
                              // ✨ NÚT THAO TÁC ĐỔI TRẠNG THÁI KHÓA / MỞ KHÓA
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _toggleUserStatus(id, status),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isLocked ? Colors.green : Colors.red,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  icon: Icon(isLocked ? Icons.lock_open_rounded : Icons.lock_rounded),
                                  // 🎯 NẾU KHÓA THÌ HIỂN THỊ CHỮ MỞ KHÓA VÀ NGƯỢC LẠI
                                  label: Text(isLocked ? "MỞ KHÓA TÀI KHOẢN" : "KHÓA TÀI KHOẢN"),
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}