import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'resolved_chats_page.dart';
import '../services/secretary_document_service.dart';

class ChatMessage {
  final String? text;
  final String? fileName;
  final bool isMe;
  final String time;

  ChatMessage({
    this.text,
    this.fileName,
    required this.isMe,
    required this.time,
  });
}

class ActiveChatPage extends StatefulWidget {
  final String title;
  final List<ChatMessage>? initialMessages;
  final bool isResolved;
  final bool isAssistant;
  final String? subtitle;
  final VoidCallback? onResolve;
  final VoidCallback? onTitleTap;
  final void Function(String text, String? fileName)? onSendMessage;

  const ActiveChatPage({
    super.key,
    this.title = 'MySect Assistant',
    this.initialMessages,
    this.isResolved = false,
    this.isAssistant = true,
    this.subtitle,
    this.onResolve,
    this.onTitleTap,
    this.onSendMessage,
  });

  @override
  State<ActiveChatPage> createState() => _ActiveChatPageState();
}

class _ActiveChatPageState extends State<ActiveChatPage> {
  final TextEditingController _textController = TextEditingController();
  late final List<ChatMessage> _messages;
  late bool _isResolved;
  String? _pendingFileName;

  @override
  void initState() {
    super.initState();
    _isResolved = widget.isResolved;
    _messages = widget.initialMessages != null
        ? List.from(widget.initialMessages!)
        : [
            ChatMessage(
              text: 'Hi there! How can I help you today?',
              isMe: false,
              time: '10:00 AM',
            ),
            ChatMessage(
              text: 'I have a question about my recent document upload.',
              isMe: true,
              time: '10:02 AM',
            ),
            ChatMessage(
              text: 'Sure, I can help with that. What seems to be the issue?',
              isMe: false,
              time: '10:05 AM',
            ),
          ];
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour > 12
        ? now.hour - 12
        : (now.hour == 0 ? 12 : now.hour);
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty && _pendingFileName == null) return;
    final attached = _pendingFileName;

    setState(() {
      _messages.add(
        ChatMessage(
          text: text.isNotEmpty ? text : null,
          fileName: attached,
          isMe: true,
          time: _getCurrentTime(),
        ),
      );
      _textController.clear();
      _pendingFileName = null;
    });

    widget.onSendMessage?.call(text, attached);

    if (widget.isAssistant && !_isResolved) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted || _isResolved) return;
        setState(() {
          _messages.add(
            ChatMessage(
              text: attached != null
                  ? 'Thanks for sharing "$attached". You can upload documents under Files or check secretary comments under Reviewed / Attention. Click Resolved once your question is answered.'
                  : 'Got it! Here is a quick tip: you can view secretary comments directly under each document in Files (Reviewed / Attention). Click Resolved when you are done.',
              isMe: false,
              time: _getCurrentTime(),
            ),
          );
        });
      });
    }
  }

  Future<void> _pickFile() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attach File for Assistant',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.folder_outlined, color: Color(0xFF062AAE)),
                  ),
                  title: Text(
                    'Select from MySect Files',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Attach a file from your vault and ask a question',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _showMySectFilesPicker();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.upload_file_rounded, color: Color(0xFF334155)),
                  ),
                  title: Text(
                    'Upload from Device',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Pick a PDF, image, or document from your device',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetCtx);
                    final file = await FilePicker.pickFile();
                    if (file != null && mounted) {
                      setState(() => _pendingFileName = file.name);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMySectFilesPicker() {
    final docs = SecretaryDocumentService.instance.documents;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select a MySect File',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a file to attach it to your message',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: docs.isEmpty
                        ? Center(
                            child: Text(
                              'No files available',
                              style: GoogleFonts.poppins(color: Colors.grey),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: docs.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (_, index) {
                              final doc = docs[index];
                              return ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.grey.shade200),
                                ),
                                leading: const Icon(
                                  Icons.insert_drive_file_rounded,
                                  color: Color(0xFF062AAE),
                                ),
                                title: Text(
                                  doc.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${doc.effectiveFolder} • ${doc.fileSize}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.pop(sheetCtx);
                                  setState(() => _pendingFileName = doc.title);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: true,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                    padding: const EdgeInsets.all(10),
                            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: widget.onTitleTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  widget.title,
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (widget.onTitleTap != null) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: Color(0xFF062AAE),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                widget.isAssistant
                                    ? Icons.auto_awesome
                                    : Icons.verified_user_rounded,
                                size: 12,
                                color: widget.isAssistant
                                    ? const Color(0xFF0284C7)
                                    : const Color(0xFF062AAE),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  widget.subtitle ?? 'MySect AI Assistant',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: widget.isAssistant
                                        ? const Color(0xFF0284C7)
                                        : const Color(0xFF062AAE),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!widget.isResolved) ...[
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.black87),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (value) {
                        if (value == 'resolved') {
                          setState(() => _isResolved = true);
                          widget.onResolve?.call();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Chat marked as resolved.',
                                style: GoogleFonts.poppins(fontSize: 12),
                              ),
                              backgroundColor: const Color(0xFF059669),
                            ),
                          );
                          Navigator.pop(context);
                        } else if (value == 'view_resolved') {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ResolvedChatsPage(),
                            ),
                          );
                        } else if (value == 'mark_unread') {
                          Navigator.pop(context, 'mark_unread');
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'resolved',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline,
                                size: 18,
                                color: Color(0xFF059669),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Mark as Resolved',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'view_resolved',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.history_rounded,
                                size: 18,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'View Resolved Chats',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'mark_unread',
                          child: Row(
                            children: [
                              const Icon(
                                Icons.mark_chat_unread_outlined,
                                size: 18,
                                color: Color(0xFF062AAE),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Mark as Unread',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (widget.isAssistant ? 1 : 0),
                itemBuilder: (context, index) {
                  if (widget.isAssistant && index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        "You're chatting with MySect AI Assistant. Responses are automated.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    );
                  }
                  final msgIndex = widget.isAssistant ? index - 1 : index;
                  return _buildMessageBubble(_messages[msgIndex]);
                },
              ),
            ),
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: message.isMe ? const Color(0xFF062AAE) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16).copyWith(
            bottomRight: message.isMe
                ? const Radius.circular(0)
                : const Radius.circular(16),
            bottomLeft: message.isMe
                ? const Radius.circular(16)
                : const Radius.circular(0),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              message.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!message.isMe && widget.isAssistant)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 11,
                      color: Color(0xFF0284C7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'MySect Assistant',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0284C7),
                      ),
                    ),
                  ],
                ),
              ),
            if (message.fileName != null)
              Padding(
                padding: EdgeInsets.only(bottom: message.text != null ? 6 : 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insert_drive_file,
                      color: message.isMe ? Colors.white : Colors.black,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        message.fileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: message.isMe ? Colors.white : Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (message.text != null)
              Text(
                message.text!,
                style: GoogleFonts.poppins(
                  color: message.isMe ? Colors.white : Colors.black,
                  fontSize: 14,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              message.time,
              style: GoogleFonts.poppins(
                color: message.isMe ? Colors.white70 : Colors.black54,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    if (_isResolved) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.grey[100]),
        child: Center(
          child: Text(
            'This chat has been resolved.',
            style: GoogleFonts.poppins(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_pendingFileName != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.insert_drive_file_rounded,
                      size: 16,
                      color: Color(0xFF062AAE),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _pendingFileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF062AAE),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _pendingFileName = null),
                      child: const Icon(Icons.close, size: 16, color: Color(0xFF062AAE)),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: _pickFile,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: _pendingFileName != null
                            ? 'Ask a question about this file...'
                            : 'Type a message...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF062AAE),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
