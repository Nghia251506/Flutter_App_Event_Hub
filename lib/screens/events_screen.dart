import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tech_events_hub/screens/registration_form.dart';
import 'package:tech_events_hub/models/event.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<Event> _events = [];
  List<String> _categories = [];
  String _selectedCategory = 'All';
  int _page = 1;
  bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchEvents(); // Load trang đầu tiên
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _fetchEvents(loadMore: true);
      }
    });
  }

  // LẤY DANH MỤC
  Future<void> _fetchCategories() async {
    const String url = 'http://192.168.1.76:1337/api/categories';//nếu dùng máy ảo thì hãy đổi lại url là localhost:1337 còn máy thật thì dùng ip của máy tính

    try {
      print('🔄 Đang gọi API Categories: $url');
      final response = await http.get(Uri.parse(url));

      print('📶 Status code Categories: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print('✅ Categories JSON nhận được:');
        print(jsonData);

        final List<dynamic> data = jsonData['data'] ?? [];

        if (data.isEmpty) {
          print('⚠️ Không có danh mục nào');
          setState(() {
            _categories = ['All'];
          });
          return;
        }

        // LẤY TRỰC TIẾP 'name' TỪ MỖI ITEM (KHÔNG CÓ ATTRIBUTES)
        final List<String> cats = data.map<String>((cat) {
          return cat['name'] as String? ?? 'Danh mục không tên';
        }).toList();

        setState(() {
          _categories = ['All', ...cats];
        });

        print('📋 Danh sách Categories sau parse: $_categories');
      } else {
        print('❌ Lỗi API Categories: ${response.body}');
      }
    } catch (e) {
      print('🚨 LỖI khi gọi API Categories: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi tải danh mục: $e')),
      );
    }
  }

  // LẤY SỰ KIỆN
  Future<void> _fetchEvents({bool loadMore = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    String url =
        'http://192.168.1.76:1337/api/events?pagination[page]=$_page&pagination[pageSize]=10';

    if (_selectedCategory != 'All') {
      // Cú pháp filter đúng cho Strapi
      url += '&filters[name][\$eq]=$_selectedCategory';
      // Nếu bạn có relation category thì dùng: filters[category][name][$eq]
    }

    try {
      print('🔄 Đang gọi API Events (trang $_page): $url');
      final response = await http.get(Uri.parse(url));

      print('📶 Status code Events: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        print('✅ Events JSON nhận được:');
        print(jsonData);

        final List<dynamic> data = jsonData['data'] ?? [];
        final List<Event> newEvents =
        data.map<Event>((json) => Event.fromJson(json)).toList();

        print('📊 Số sự kiện nhận được: ${newEvents.length}');

        setState(() {
          if (loadMore) {
            _events.addAll(newEvents);
          } else {
            _events = newEvents;
          }
          _page++;
          _isLoading = false;
        });

        print('📈 Tổng sự kiện hiện tại: ${_events.length}');
      } else {
        print('❌ Lỗi API Events: ${response.body}');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('🚨 LỖI khi gọi API Events: $e');
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi tải sự kiện: $e')),
      );
    }
  }

  void _filterByCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _page = 1;
      _events.clear();
    });
    _fetchEvents();
    print('🔍 Filter theo: $category');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sự Kiện'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: DropdownButton<String>(
              value: _selectedCategory,
              items: _categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (value) {
                if (value != null) _filterByCategory(value);
              },
            ),
          ),
        ],
      ),
      body: _events.isEmpty && !_isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _categories.isEmpty
                  ? 'Đang tải dữ liệu...'
                  : 'Chưa có sự kiện nào',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                _fetchCategories();
                _fetchEvents();
              },
              child: const Text('Tải lại'),
            ),
          ],
        ),
      )
          : ListView.builder(
        controller: _scrollController,
        itemCount: _events.length + (_isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _events.length) {
            return const Center(child: CircularProgressIndicator());
          }
          final event = _events[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(
                event.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(event.description),
              trailing: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          RegistrationForm(eventId: event.id),
                    ),
                  );
                },
                child: const Text('Đăng Ký'),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}