import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/pinned_fab_body.dart';
import '../widgets/app_top_header.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/company_service.dart';
import '../services/ssm_filing_service.dart';
import 'resolved_chats_page.dart';
import 'active_chat_page.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatConversation {
  final String id;
  final String title;
  final String? subtitle;
  final String? filingId;
  final String time;
  final String lastMessage;
  final List<ChatMessage> messages;
  final int unreadCount;
  final bool isAssistant;
  final DateTime sortTime;

  const _ChatConversation({
    required this.id,
    required this.title,
    this.subtitle,
    this.filingId,
    required this.time,
    required this.lastMessage,
    required this.messages,
    required this.sortTime,
    this.unreadCount = 0,
    this.isAssistant = false,
  });
}

class _ChatPageState extends State<ChatPage> {
  String _searchQuery = '';
  final Set<String> _pinnedConversationIds = {};
  final Set<String> _resolvedConversationIds = {};
  final List<_ChatConversation> _conversations = [
    _ChatConversation(
      id: 'general-support',
      title: 'General Support',
      time: '10:05 AM',
      lastMessage: 'Sure, I can help with that. What seems to be the issue?',
      sortTime: DateTime(2026, 11, 26, 10, 5),
      unreadCount: 1,
      isAssistant: true,
      messages: [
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
      ],
    ),
  ];

  void _openNewConversation(String title) {
    final nowDt = DateTime.now();
    final now = TimeOfDay.now().format(context);
    final id = 'ai-${nowDt.millisecondsSinceEpoch}';
    final newConv = _ChatConversation(
      id: id,
      title: title,
      time: now,
      lastMessage: 'Hi! Ask me anything about your files or compliance.',
      sortTime: nowDt,
      messages: [
        ChatMessage(
          text: 'Hi! I am MySect AI Assistant. How can I help you with $title?',
          isMe: false,
          time: now,
        ),
      ],
      unreadCount: 0,
      isAssistant: true,
    );
    setState(() {
      _conversations.insert(0, newConv);
    });
    SsmFilingService.instance.markChatRead(id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveChatPage(
          title: title,
          initialMessages: newConv.messages,
          isResolved: false,
          isAssistant: true,
          onResolve: () {
            setState(() {
              _resolvedConversationIds.add(id);
            });
          },
        ),
      ),
    );
  }

  void _showNewChatOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Start a New Conversation',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: const Color(0xFFEFF6FF),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF062AAE),
                  child: Icon(Icons.person_rounded, color: Colors.white, size: 20),
                ),
                title: Text(
                  'Chat with Corporate Secretary',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Message Lim Mei Ling (MIA) directly',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _openNewSecretaryChat();
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: const Color(0xFFF0F9FF),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF0284C7),
                  child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                ),
                title: Text(
                  'MySect AI Assistant',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                subtitle: Text(
                  'Instant automated compliance help',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _openNewConversation('MySect AI Assistant');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openNewSecretaryChat() {
    final subjectCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Message Corporate Secretary',
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Subject',
                hintText: 'e.g. Question about Annual Return',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageCtrl,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Message',
                hintText: 'Write your message to Lim Mei Ling (MIA)...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              final subject = subjectCtrl.text.trim();
              final msg = messageCtrl.text.trim();
              if (msg.isEmpty) return;
              final company = CompanyService.instance.selectedCompany;
              final filing = SsmFilingService.instance.submitNewFiling(
                companyName:
                    company?.name ?? 'Data Center Specialists Sdn Bhd (M)',
                companySsmNo: company?.ssmNo ?? '202101039281 (1429581-X)',
                filingType: 'General Submission & Inquiry',
                title: subject.isEmpty ? 'General Inquiry' : subject,
                description: msg,
                initialNote: msg,
                files: const [],
                deadline: DateFormat('yyyy-MM-dd').format(
                  DateTime.now().add(const Duration(days: 7)),
                ),
              );
              Navigator.pop(ctx);
              SsmFilingService.instance.markChatRead(filing.id);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ActiveChatPage(
                    title: filing.title,
                    subtitle: filing.assignedSecretary,
                    isResolved: false,
                    isAssistant: false,
                    initialMessages: filing.messages
                        .map(
                          (m) => ChatMessage(
                            text: m.text,
                            isMe: !m.isFromSecretary,
                            time: m.time,
                          ),
                        )
                        .toList(),
                    onSendMessage: (text, fileName) {
                      final body = text.isNotEmpty
                          ? text
                          : 'Attached ${fileName ?? 'document'}';
                      SsmFilingService.instance.sendClientReply(
                        filing.id,
                        body,
                        attachments: fileName != null ? [fileName] : null,
                      );
                    },
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF062AAE),
              foregroundColor: Colors.white,
            ),
            child: Text('Send', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showTaskDetailsSheet(String filingId) {
    final matches = SsmFilingService.instance.filings
        .where((f) => f.id == filingId)
        .toList();
    if (matches.isEmpty) return;
    final filing = matches.first;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      filing.title,
                      style: GoogleFonts.poppins(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                '${filing.assignedSecretary} • ${filing.referenceNo}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${filing.filingType} • Due ${filing.deadline}',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF062AAE),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Documents in this Task (${filing.attachedFiles.length})',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              if (filing.attachedFiles.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No documents attached to this task yet.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                )
              else
                ...filing.attachedFiles.map(
                  (file) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description_rounded,
                          size: 18,
                          color: Color(0xFF062AAE),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            file,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<_ChatConversation> _allConversations() {
    final List<_ChatConversation> list = [];
    final service = SsmFilingService.instance;

    for (final filing in service.filings) {
      if (_resolvedConversationIds.contains(filing.id)) continue;
      if (filing.messages.isEmpty) continue;
      final latest = filing.messages.last;
      final unread = service.isChatRead(filing.id)
          ? 0
          : (service.isChatManuallyUnread(filing.id) || latest.isFromSecretary
              ? 1
              : 0);
      list.add(
        _ChatConversation(
          id: filing.id,
          filingId: filing.id,
          title: filing.title,
          subtitle: filing.assignedSecretary,
          time: latest.time,
          lastMessage: '${latest.senderName}: ${latest.text}',
          sortTime: filing.submittedDate,
          unreadCount: unread,
          isAssistant: false,
          messages: filing.messages
              .map(
                (m) => ChatMessage(
                  text: m.text,
                  isMe: !m.isFromSecretary,
                  time: m.time,
                ),
              )
              .toList(),
        ),
      );
    }

    for (final c in _conversations) {
      if (_resolvedConversationIds.contains(c.id)) continue;
      final unread = service.isChatRead(c.id)
          ? 0
          : (service.isChatManuallyUnread(c.id) && c.unreadCount == 0
              ? 1
              : c.unreadCount);
      list.add(
        _ChatConversation(
          id: c.id,
          title: c.title,
          time: c.time,
          lastMessage: c.lastMessage,
          sortTime: c.sortTime,
          messages: c.messages,
          unreadCount: unread,
          isAssistant: c.isAssistant,
        ),
      );
    }

    final pinned = list.where((c) => _pinnedConversationIds.contains(c.id)).toList()
      ..sort((a, b) => b.sortTime.compareTo(a.sortTime));
    final unpinned = list.where((c) => !_pinnedConversationIds.contains(c.id)).toList()
      ..sort((a, b) => b.sortTime.compareTo(a.sortTime));
    return [...pinned, ...unpinned];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: buildBodyWithPinnedFab(
            body: SafeArea(
        top: false,
        child: Column(
          children: [
            const AppTopHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTopHeader.horizontalPadding,
                0,
                AppTopHeader.horizontalPadding,
                AppTopHeader.titleBottomSpacing,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Chats',
                    style: AppTopHeader.pageTitleStyle(),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ResolvedChatsPage(),
                        ),
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(seconds: 3),
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF062AAE),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF062AAE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Resolve',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.toLowerCase();
                          });
                        },
                        decoration: InputDecoration(
                          icon: const Icon(
                            Icons.search,
                            color: Colors.grey,
                            size: 28,
                          ),
                          hintText: 'Search message',
                          hintStyle: GoogleFonts.poppins(
                            color: Colors.grey[600],
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedBuilder(
                      animation: SsmFilingService.instance,
                      builder: (context, _) {
                        final all = _allConversations();
                        final filtered = all.where((c) {
                          if (_searchQuery.isEmpty) return true;
                          return c.title.toLowerCase().contains(_searchQuery) ||
                              c.lastMessage.toLowerCase().contains(_searchQuery);
                        }).toList();

                        if (filtered.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 32),
                            child: Center(
                              child: Text(
                                'No results found for "$_searchQuery"',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          );
                        }

                        return Column(
                          children: filtered.map(_buildChatCard).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
            fab: FloatingActionButton(
        heroTag: 'chat_fab',
        onPressed: _showNewChatOptions,
        backgroundColor: const Color(0xFF062AAE),
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add_comment_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
          ),
    );
  }

  Widget _buildChatCard(_ChatConversation conv) {
    final isPinned = _pinnedConversationIds.contains(conv.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isPinned
            ? Border.all(color: const Color(0xFFBFDBFE), width: 1.2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onLongPress: () {
            setState(() {
              if (isPinned) {
                _pinnedConversationIds.remove(conv.id);
              } else {
                _pinnedConversationIds.add(conv.id);
              }
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                dismissDirection: DismissDirection.down,
                content: Text(
                  isPinned
                      ? 'Unpinned "${conv.title}"'
                      : 'Pinned "${conv.title}" to top',
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
                backgroundColor: const Color(0xFF062AAE),
                duration: const Duration(seconds: 3),
              ),
            );
          },
          onTap: () async {
            SsmFilingService.instance.markChatRead(conv.id);
            final result = await Navigator.push<String>(
              context,
              MaterialPageRoute(
                builder: (context) => ActiveChatPage(
                  title: conv.title,
                  subtitle: conv.subtitle,
                  initialMessages: conv.messages,
                  isResolved: false,
                  isAssistant: conv.isAssistant,
                  onTitleTap: conv.filingId != null
                      ? () => _showTaskDetailsSheet(conv.filingId!)
                      : null,
                  onSendMessage: conv.filingId != null
                      ? (text, fileName) {
                          final body = text.isNotEmpty
                              ? text
                              : 'Attached ${fileName ?? 'document'}';
                          SsmFilingService.instance.sendClientReply(
                            conv.filingId!,
                            body,
                            attachments: fileName != null ? [fileName] : null,
                          );
                        }
                      : null,
                  onResolve: () {
                    setState(() {
                      _resolvedConversationIds.add(conv.id);
                    });
                  },
                ),
              ),
            );
            if (result == 'mark_unread' && mounted) {
              SsmFilingService.instance.markChatUnread(conv.id);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: conv.isAssistant
                        ? const Color(0xFFE0F2FE)
                        : const Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: conv.isAssistant
                          ? const Color(0xFFBAE6FD)
                          : const Color(0xFFDBEAFE),
                    ),
                  ),
                  child: Icon(
                    conv.isAssistant
                        ? Icons.auto_awesome
                        : Icons.person_rounded,
                    color: conv.isAssistant
                        ? const Color(0xFF0284C7)
                        : const Color(0xFF062AAE),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              conv.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black,
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isPinned) ...[
                            Icon(
                              Icons.push_pin_rounded,
                              size: 13,
                              color: conv.isAssistant
                                  ? const Color(0xFF0284C7)
                                  : const Color(0xFF062AAE),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            conv.time,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              conv.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: conv.unreadCount > 0
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: conv.unreadCount > 0
                                    ? Colors.black87
                                    : Colors.grey[600],
                              ),
                            ),
                          ),
                          if (conv.unreadCount > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFFDC2626),
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 20,
                                minHeight: 20,
                              ),
                              child: Center(
                                child: Text(
                                  '${conv.unreadCount}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    height: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
