import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';

class ChatMessage {
  final String text;
  final bool isMe;
  final String time;

  ChatMessage({required this.text, required this.isMe, required this.time});
}

class HarleyChatDetailScreen extends StatefulWidget {
  final String contactName;
  final String phoneNumber;
  final List<ChatMessage> initialMessages;
  final Function(List<ChatMessage>) onMessagesUpdated;

  const HarleyChatDetailScreen({
    super.key,
    required this.contactName,
    required this.phoneNumber,
    required this.initialMessages,
    required this.onMessagesUpdated,
  });

  @override
  State<HarleyChatDetailScreen> createState() => _HarleyChatDetailScreenState();
}

class _HarleyChatDetailScreenState extends State<HarleyChatDetailScreen> {
  final Color neonGreen = const Color(0xFF00FF41);
  final Color neonCyan = const Color(0xFF00F3FF);
  final TextEditingController _msgController = TextEditingController();
  late List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.from(widget.initialMessages);
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    final now = TimeOfDay.now();
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

    setState(() {
      _messages.add(ChatMessage(text: text, isMe: true, time: timeStr));
      _msgController.clear();
    });
    widget.onMessagesUpdated(_messages);
  }

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07080B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0D12),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.contactName, style: TextStyle(color: neonGreen, fontSize: 16)),
            Text(widget.phoneNumber, style: TextStyle(color: neonCyan, fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.call, color: neonGreen),
            tooltip: "SIM Call",
            onPressed: () {
              if (widget.phoneNumber.isNotEmpty) {
                FlutterPhoneDirectCaller.callNumber(widget.phoneNumber);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Text(
                      "// ENCRYPTED_CHANNEL_READY\nSend first message...",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      return Align(
                        alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                          decoration: BoxDecoration(
                            color: msg.isMe ? neonGreen.withOpacity(0.15) : const Color(0xFF10151F),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: msg.isMe ? neonGreen.withOpacity(0.6) : neonCyan.withOpacity(0.4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(msg.text, style: const TextStyle(color: Colors.white, fontSize: 15)),
                              const SizedBox(height: 4),
                              Text(msg.time, style: TextStyle(color: neonCyan, fontSize: 10)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0B0D12),
              border: Border(top: BorderSide(color: neonGreen.withOpacity(0.3))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    onSubmitted: (_) => _sendMessage(),
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Type message...",
                      hintStyle: TextStyle(color: Colors.grey[600]),
                      filled: true,
                      fillColor: const Color(0xFF121722),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: CircleAvatar(
                    backgroundColor: neonGreen,
                    child: const Icon(Icons.send, color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
