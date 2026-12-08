import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'story_viewer_screen.dart';
import 'chat_detail_screen.dart';

void main() {
  runApp(const HarleyCallApp());
}

class HarleyCallApp extends StatelessWidget {
  const HarleyCallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HARLEY CALL',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07080B),
        primaryColor: const Color(0xFF00FF41),
        textTheme: GoogleFonts.shareTechMonoTextTheme(ThemeData.dark().textTheme),
      ),
      home: const HarleyHomeScreen(),
    );
  }
}

class ChatThread {
  final String name;
  final String phone;
  List<ChatMessage> messages;

  ChatThread({required this.name, required this.phone, required this.messages});
}

class HarleyHomeScreen extends StatefulWidget {
  const HarleyHomeScreen({super.key});

  @override
  State<HarleyHomeScreen> createState() => _HarleyHomeScreenState();
}

class _HarleyHomeScreenState extends State<HarleyHomeScreen> {
  int _currentIndex = 0;
  String _phoneNumber = "";

  final Color neonGreen = const Color(0xFF00FF41);
  final Color neonCyan = const Color(0xFF00F3FF);
  final Color darkBg = const Color(0xFF07080B);

  // الاستوري
  final List<HarleyStoryItem> _stories = [
    HarleyStoryItem(
      id: "1",
      username: "HARLEY_01",
      imageUrl: "https://images.unsplash.com/photo-1526374965328-7f61d4dc18c5?w=900",
      caption: "Night mode active // HARLEY CALL",
      timeAgo: "15m ago",
      likes: 12,
      comments: ["جامد يا هارلي", "الستايل رايق"],
    ),
    HarleyStoryItem(
      id: "2",
      username: "HARLEY_02",
      imageUrl: "https://images.unsplash.com/photo-1518770660439-4636190af475?w=900",
      caption: "System online",
      timeAgo: "1h ago",
      likes: 7,
    ),
  ];

  // محادثات الشات
  final List<ChatThread> _chats = [
    ChatThread(
      name: "HARLEY_NODE_1",
      phone: "01000000001",
      messages: [
        ChatMessage(text: "أهلاً بيك في HARLEY CALL", isMe: false, time: "02:10"),
      ],
    ),
    ChatThread(
      name: "HARLEY_NODE_2",
      phone: "01000000002",
      messages: [
        ChatMessage(text: "الشبكة شغالة تمام", isMe: false, time: "02:25"),
      ],
    ),
  ];

  // جهات الاتصال
  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  bool _contactsLoading = false;
  bool _contactsPermissionDenied = false;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() {
      _contactsLoading = true;
      _contactsPermissionDenied = false;
    });

    if (await FlutterContacts.requestPermission()) {
      final list = await FlutterContacts.getContacts(withProperties: true);
      setState(() {
        _contacts = list;
        _filteredContacts = list;
        _contactsLoading = false;
      });
    } else {
      setState(() {
        _contactsPermissionDenied = true;
        _contactsLoading = false;
      });
    }
  }

  void _filterContacts(String query) {
    final q = query.toLowerCase();
    setState(() {
      _filteredContacts = _contacts.where((c) {
        final nameMatch = c.displayName.toLowerCase().contains(q);
        final phoneMatch = c.phones.any((p) => p.number.contains(q));
        return nameMatch || phoneMatch;
      }).toList();
    });
  }

  void _onNumberTap(String digit) {
    setState(() {
      if (_phoneNumber.length < 15) _phoneNumber += digit;
    });
  }

  void _onDeleteTap() {
    setState(() {
      if (_phoneNumber.isNotEmpty) {
        _phoneNumber = _phoneNumber.substring(0, _phoneNumber.length - 1);
      }
    });
  }

  Future<void> _makeDirectCall([String? customNumber]) async {
    final target = customNumber ?? _phoneNumber;
    if (target.isNotEmpty) {
      await FlutterPhoneDirectCaller.callNumber(target);
    }
  }

  void _openOrCreateChat(String name, String phone) {
    int idx = _chats.indexWhere((c) => c.phone == phone);
    if (idx == -1) {
      setState(() {
        _chats.insert(0, ChatThread(name: name, phone: phone, messages: []));
      });
      idx = 0;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HarleyChatDetailScreen(
          contactName: _chats[idx].name,
          phoneNumber: _chats[idx].phone,
          initialMessages: _chats[idx].messages,
          onMessagesUpdated: (updated) {
            setState(() {
              _chats[idx].messages = updated;
            });
          },
        ),
      ),
    );
  }

  void _openStory(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HarleyStoryViewerScreen(
          story: _stories[index],
          onStoryUpdated: (updated) => setState(() => _stories[index] = updated),
        ),
      ),
    );
  }

  void _addQuickStoryDialog() {
    final captionCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0D1117),
        title: Text("// NEW_HARLEY_STORY", style: TextStyle(color: neonGreen)),
        content: TextField(
          controller: captionCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Write story caption...",
            hintStyle: const TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: neonCyan)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("CANCEL", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              final cap = captionCtrl.text.trim().isEmpty ? "New HARLEY story" : captionCtrl.text.trim();
              setState(() {
                _stories.insert(
                  0,
                  HarleyStoryItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    username: "HARLEY_ME",
                    imageUrl: "https://images.unsplash.com/photo-1510511459019-5dda7724fd87?w=900",
                    caption: cap,
                    timeAgo: "Just now",
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            child: Text("POST", style: TextStyle(color: neonGreen)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: darkBg,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.terminal, color: neonGreen, size: 22),
            const SizedBox(width: 8),
            Text(
              "HARLEY CALL",
              style: TextStyle(
                color: neonGreen,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [Shadow(color: neonGreen, blurRadius: 10)],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: neonCyan),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text("GSM + NET", style: TextStyle(color: neonCyan, fontSize: 11)),
          )
        ],
      ),
      body: Column(
        children: [
          // شريط الاستوري العلوي الثابت زي تليجرام
          Container(
            color: const Color(0xFF0A0D12),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 84,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: _stories.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: GestureDetector(
                        onTap: _addQuickStoryDialog,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: neonCyan, width: 2),
                                boxShadow: [BoxShadow(color: neonCyan.withOpacity(0.35), blurRadius: 10)],
                              ),
                              child: CircleAvatar(
                                radius: 23,
                                backgroundColor: const Color(0xFF141923),
                                child: Icon(Icons.add, color: neonCyan),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text("MY_STORY", style: TextStyle(fontSize: 10, color: neonCyan)),
                          ],
                        ),
                      ),
                    );
                  }

                  final storyIdx = index - 1;
                  final story = _stories[storyIdx];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: GestureDetector(
                      onTap: () => _openStory(storyIdx),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: neonGreen, width: 2),
                              boxShadow: [BoxShadow(color: neonGreen.withOpacity(0.4), blurRadius: 10)],
                            ),
                            child: CircleAvatar(
                              radius: 23,
                              backgroundColor: const Color(0xFF141923),
                              child: Icon(Icons.person, color: neonGreen),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(story.username, style: const TextStyle(fontSize: 10, color: Colors.white70)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Divider(height: 1, color: neonGreen.withOpacity(0.25)),

          // التبويبات الثلاثة (لوحة الاتصال + الشات + جهات الاتصال)
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                _buildDialerTab(),
                _buildChatsTab(),
                _buildContactsTab(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: neonGreen.withOpacity(0.3), width: 1)),
        ),
        child: BottomNavigationBar(
          backgroundColor: const Color(0xFF0B0D12),
          selectedItemColor: neonGreen,
          unselectedItemColor: Colors.grey[600],
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dialpad), label: "DIAL [SIM]"),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: "CHAT"),
            BottomNavigationBarItem(icon: Icon(Icons.contacts_outlined), label: "CONTACTS"),
          ],
        ),
      ),
    );
  }

  Widget _buildDialerTab() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['*', '0', '#'],
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1117),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: neonGreen.withOpacity(0.5)),
            boxShadow: [BoxShadow(color: neonGreen.withOpacity(0.1), blurRadius: 15)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _phoneNumber.isEmpty ? "HARLEY_TARGET_NUM..." : _phoneNumber,
                  style: TextStyle(
                    fontSize: _phoneNumber.isEmpty ? 17 : 28,
                    color: _phoneNumber.isEmpty ? Colors.grey[700] : neonGreen,
                    letterSpacing: 2,
                    shadows: _phoneNumber.isEmpty ? [] : [Shadow(color: neonGreen, blurRadius: 8)],
                  ),
                ),
              ),
              if (_phoneNumber.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.backspace_outlined, color: neonCyan),
                  onPressed: _onDeleteTap,
                ),
            ],
          ),
        ),
        ...keys.map(
          (row) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: row.map((digit) => _buildNeonKey(digit)).toList(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _makeDirectCall(),
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: neonGreen.withOpacity(0.15),
              border: Border.all(color: neonGreen, width: 2),
              boxShadow: [BoxShadow(color: neonGreen.withOpacity(0.5), blurRadius: 20)],
            ),
            child: Icon(Icons.call, color: neonGreen, size: 32),
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildNeonKey(String digit) {
    return InkWell(
      onTap: () => _onNumberTap(digit),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 66,
        height: 66,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0E1218),
          border: Border.all(color: neonCyan.withOpacity(0.4), width: 1.2),
          boxShadow: [BoxShadow(color: neonCyan.withOpacity(0.08), blurRadius: 8)],
        ),
        child: Text(
          digit,
          style: TextStyle(
            fontSize: 26,
            color: Colors.white,
            shadows: [Shadow(color: neonCyan, blurRadius: 6)],
          ),
        ),
      ),
    );
  }

  Widget _buildChatsTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text("// HARLEY_ENCRYPTED_CHATS", style: TextStyle(color: neonGreen, fontSize: 13)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _chats.length,
            itemBuilder: (context, index) {
              final chat = _chats[index];
              final lastMsg = chat.messages.isNotEmpty
                  ? chat.messages.last.text
                  : "Tap to start chat...";
              final lastTime = chat.messages.isNotEmpty ? chat.messages.last.time : "";

              return ListTile(
                onTap: () => _openOrCreateChat(chat.name, chat.phone),
                leading: CircleAvatar(
                  backgroundColor: neonGreen.withOpacity(0.12),
                  child: Icon(Icons.security, color: neonGreen, size: 20),
                ),
                title: Text(chat.name, style: const TextStyle(color: Colors.white)),
                subtitle: Text(lastMsg, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                trailing: Text(lastTime, style: TextStyle(color: neonCyan, fontSize: 11)),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContactsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: _filterContacts,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Search contacts...",
              hintStyle: TextStyle(color: Colors.grey[500]),
              prefixIcon: Icon(Icons.search, color: neonCyan),
              filled: true,
              fillColor: const Color(0xFF0D1117),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: neonCyan.withOpacity(0.4)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: neonGreen),
              ),
            ),
          ),
        ),
        Expanded(
          child: _contactsLoading
              ? Center(child: CircularProgressIndicator(color: neonGreen))
              : _contactsPermissionDenied
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text("Permission needed to show contacts", style: TextStyle(color: Colors.grey[400])),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: neonGreen, foregroundColor: Colors.black),
                            onPressed: _loadContacts,
                            child: const Text("ALLOW CONTACTS"),
                          ),
                        ],
                      ),
                    )
                  : _filteredContacts.isEmpty
                      ? Center(child: Text("No contacts found", style: TextStyle(color: Colors.grey[500])))
                      : ListView.builder(
                          itemCount: _filteredContacts.length,
                          itemBuilder: (context, index) {
                            final contact = _filteredContacts[index];
                            final phone = contact.phones.isNotEmpty ? contact.phones.first.number : "No Number";

                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: neonCyan.withOpacity(0.15),
                                child: Text(
                                  contact.displayName.isNotEmpty ? contact.displayName[0].toUpperCase() : "#",
                                  style: TextStyle(color: neonCyan, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(contact.displayName, style: const TextStyle(color: Colors.white)),
                              subtitle: Text(phone, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.chat_bubble_outline, color: neonCyan, size: 20),
                                    onPressed: () {
                                      if (contact.phones.isNotEmpty) {
                                        _openOrCreateChat(contact.displayName, phone);
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.call, color: neonGreen, size: 22),
                                    onPressed: () {
                                      if (contact.phones.isNotEmpty) {
                                        _makeDirectCall(phone);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}
