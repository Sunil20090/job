import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:job/constants/theme_constant.dart';

class ChatScreen extends StatefulWidget {
  final String chatRoomId;
  final String currentUserId;
  final String currentUserName;
  final String receiverName;
  final String? receiverImageUrl;

  const ChatScreen({
    super.key,
    required this.chatRoomId,
    required this.currentUserId,
    required this.currentUserName,
    required this.receiverName,
    this.receiverImageUrl,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final DatabaseReference _messagesRef;

  bool _isSending = false;

  @override
  void initState() {
    super.initState();

    _messagesRef = FirebaseDatabase.instance.ref(
      'chats/${widget.chatRoomId}/messages',
    );

    clearExistingChat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();

    if (message.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    try {
      final messageRef = _messagesRef.push();

      await messageRef.set({
        'id': messageRef.key,
        'senderId': widget.currentUserId,
        'senderName': widget.currentUserName,
        'message': message,
        'timestamp': ServerValue.timestamp,
      });

      _messageController.clear();
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to send message. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  String _formatTime(int timestamp) {
    return DateFormat(
      'hh:mm a',
    ).format(DateTime.fromMillisecondsSinceEpoch(timestamp));
  }

  String _formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) return 'Today';
    if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }

    return DateFormat('dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColor.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: ThemeColor.textColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 21,
              backgroundColor: ThemeColor.primaryBlue.withOpacity(0.10),
              backgroundImage:
                  widget.receiverImageUrl != null &&
                      widget.receiverImageUrl!.isNotEmpty
                  ? NetworkImage(widget.receiverImageUrl!)
                  : null,
              child:
                  widget.receiverImageUrl == null ||
                      widget.receiverImageUrl!.isEmpty
                  ? Text(
                      widget.receiverName.isNotEmpty
                          ? widget.receiverName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: ThemeColor.primaryBlue,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.receiverName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ThemeColor.textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Chat',
                    style: TextStyle(
                      color: ThemeColor.secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: _messagesRef.orderByChild('timestamp').onValue,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildMessageState(
                    Icons.error_outline_rounded,
                    'Unable to load messages',
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: ThemeColor.primaryBlue,
                    ),
                  );
                }

                final data = snapshot.data?.snapshot;

                if (data == null || !data.exists) {
                  return _buildMessageState(
                    Icons.waving_hand_rounded,
                    'Start a conversation',
                    subtitle: 'Send a message to get things started.',
                  );
                }

                final messages = data.children.toList()
                  ..sort((a, b) {
                    final aValue = a.value as Map?;
                    final bValue = b.value as Map?;

                    final aTime = aValue?['timestamp'] as num? ?? 0;
                    final bTime = bValue?['timestamp'] as num? ?? 0;

                    return aTime.compareTo(bTime);
                  });

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final raw = messages[index].value;

                    if (raw is! Map) {
                      return const SizedBox.shrink();
                    }

                    final message = Map<dynamic, dynamic>.from(raw);

                    final senderId = message['senderId']?.toString() ?? '';
                    final messageText = message['message']?.toString() ?? '';
                    final timestamp =
                        (message['timestamp'] as num?)?.toInt() ?? 0;

                    final isMe = senderId == widget.currentUserId;

                    final previousRaw = index > 0
                        ? messages[index - 1].value
                        : null;
                    final previousMessage = previousRaw is Map
                        ? previousRaw
                        : null;
                    final previousTimestamp =
                        (previousMessage?['timestamp'] as num?)?.toInt() ?? 0;

                    final showDateDivider =
                        index == 0 ||
                        _formatDate(previousTimestamp) !=
                            _formatDate(timestamp);

                    return Column(
                      children: [
                        if (showDateDivider) _buildDateDivider(timestamp),
                        Padding(
                          padding: EdgeInsets.only(
                            top: 3,
                            bottom: 5,
                            left: isMe ? 40 : 0,
                            right: isMe ? 0 : 40,
                          ),
                          child: Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: _buildMessageBubble(
                              message: messageText,
                              timestamp: timestamp,
                              isMe: isMe,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble({
    required String message,
    required int timestamp,
    required bool isMe,
  }) {
    return Container(
      constraints: BoxConstraints(
        // Short messages stay compact; long messages wrap.
        maxWidth: MediaQuery.of(context).size.width * 0.76,
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 7),
      decoration: BoxDecoration(
        color: isMe ? ThemeColor.primaryBlue : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isMe ? 18 : 5),
          bottomRight: Radius.circular(isMe ? 5 : 18),
        ),
        border: isMe
            ? null
            : Border.all(color: const Color(0xFFE9EDF2), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            message,
            textAlign: TextAlign.left,
            softWrap: true,
            style: TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: isMe ? Colors.white : ThemeColor.textColor,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                timestamp > 0 ? _formatTime(timestamp) : 'Sending...',
                style: TextStyle(
                  fontSize: 10,
                  color: isMe
                      ? Colors.white.withOpacity(0.75)
                      : ThemeColor.secondaryText,
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.done_all_rounded,
                  size: 14,
                  color: Colors.white.withOpacity(0.75),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateDivider(int timestamp) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 18),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _formatDate(timestamp),
            style: const TextStyle(
              color: ThemeColor.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Type your message...',
                  hintStyle: const TextStyle(
                    color: ThemeColor.secondaryText,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: ThemeColor.backgroundColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: const BorderSide(
                      color: ThemeColor.primaryBlue,
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 48,
              width: 48,
              child: ElevatedButton(
                onPressed: _isSending ? null : _sendMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ThemeColor.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                  elevation: 0,
                ),
                child: _isSending
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 21),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageState(IconData icon, String title, {String? subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: ThemeColor.primaryBlue.withOpacity(0.65),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: ThemeColor.textColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: ThemeColor.secondaryText,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void clearExistingChat() {
    // _messagesRef.remove();
  }
}
