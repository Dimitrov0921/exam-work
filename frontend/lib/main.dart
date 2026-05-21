import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() => runApp(const MaterialApp(home: EmployeePage()));

// ─── Color palette ────────────────────────────────────────────────────────────
const _navy    = Color(0xFF1A2B4A);
const _accent  = Color(0xFF3B7BE8);
const _surface = Color(0xFFF4F6FB);
const _border  = Color(0xFFDDE3EE);
const _textSub = Color(0xFF7A8BAA);

// ─── Column definitions ───────────────────────────────────────────────────────
const _cols = ['ID', 'Нэр', 'Хэлтэс', 'Тушаал', 'Огноо'];
final _flex  = [1,    3,    2,        3,        2    ];

class EmployeePage extends StatefulWidget {
  const EmployeePage({super.key});
  @override
  State<EmployeePage> createState() => _State();
}

class _State extends State<EmployeePage> {
  final _dio       = Dio();
  List  _employees = [];
  bool  _isLoading = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final res = await _dio.get('http://localhost:8000/employees');
      setState(() => _employees = res.data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _employees = []);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Алдаа гарлаа: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: _navy,
        elevation: 0,
        title: const Text(
          'Employee Dashboard',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
            letterSpacing: 0.4,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: _load,
            tooltip: 'Refresh',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: _accent),
            )
          : Column(
              children: [
                // ── Table header ──────────────────────────────────────────────
                Container(
                  color: _navy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                  child: Row(
                    children: List.generate(_cols.length, (i) => Expanded(
                      flex: _flex[i],
                      child: Text(
                        _cols[i],
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          letterSpacing: 0.8,
                        ),
                      ),
                    )),
                  ),
                ),

                // ── Rows ──────────────────────────────────────────────────────
                Expanded(
                  child: _employees.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 48, color: _textSub),
                              const SizedBox(height: 12),
                              const Text('Өгөгдөл олдсонгүй',
                                  style: TextStyle(color: _textSub)),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: _employees.length,
                          separatorBuilder: (_, __) =>
                              const Divider(height: 1, color: _border),
                          itemBuilder: (ctx, i) {
                            final e = _employees[i];
                            final isEven = i % 2 == 0;
                            return _EmployeeRow(
                              index:      i + 1,
                              employee:   e,
                              isEven:     isEven,
                            );
                          },
                        ),
                ),

                // ── Footer ────────────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: _border)),
                    color: Colors.white,
                  ),
                  child: Text(
                    '${_employees.length} ажилтан олдлоо',
                    style: const TextStyle(
                      color: _textSub,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

// ─── Single row widget ────────────────────────────────────────────────────────
class _EmployeeRow extends StatelessWidget {
  final int    index;
  final dynamic employee;
  final bool   isEven;

  const _EmployeeRow({
    required this.index,
    required this.employee,
    required this.isEven,
  });

  @override
  Widget build(BuildContext context) {
    final e    = employee;
    final dept = (e['department'] ?? '').toString();

    return Container(
      color: isEven ? Colors.white : _surface,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          // ID
          Expanded(
            flex: 1,
            child: Text(
              '$index',
              style: const TextStyle(
                color: _textSub, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          // Name
          Expanded(
            flex: 3,
            child: Text(
              '${e["first_name"] ?? ""} ${e["last_name"] ?? ""}',
              style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: _navy),
            ),
          ),
          // Department badge
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _DeptBadge(dept),
            ),
          ),
          // Position
          Expanded(
            flex: 3,
            child: Text(
              e['position'] ?? '',
              style: const TextStyle(fontSize: 13, color: Color(0xFF2D3A50)),
            ),
          ),
          // Hire date
          Expanded(
            flex: 2,
            child: Text(
              e['hire_date'] ?? '',
              style: const TextStyle(fontSize: 12, color: _textSub),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Department colour badge ──────────────────────────────────────────────────
class _DeptBadge extends StatelessWidget {
  final String dept;
  const _DeptBadge(this.dept);

  static const _colors = {
    'IT':      (Color(0xFFE8F0FE), Color(0xFF3B7BE8)),
    'HR':      (Color(0xFFFFF0F6), Color(0xFFD63384)),
    'Finance': (Color(0xFFFFF8E1), Color(0xFFE6A817)),
  };

  @override
  Widget build(BuildContext context) {
    final pair = _colors[dept] ?? (const Color(0xFFEEEEEE), _textSub);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        pair.$1,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        dept,
        style: TextStyle(
          color:      pair.$2,
          fontSize:   11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
