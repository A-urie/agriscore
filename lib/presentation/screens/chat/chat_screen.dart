import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/chat_message.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/chat_provider.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final conversations = chat.getConversations();

    if (conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text('Aucune conversation',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              user?.role == 'agriculteur'
                  ? 'Contactez votre agent de terrain'
                  : 'Contactez les agriculteurs',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            if (user != null)
              _NewConversationButton(user: user, chat: chat),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: conversations.length + 1,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == 0) {
          if (user != null) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NewConversationButton(user: user, chat: chat),
            );
          }
          return const SizedBox.shrink();
        }
        final c = conversations[index - 1];
        final convId = c['conversationId'] as String;
        final unread = c['unread'] as int;
        final ids = convId.split('_');
        final otherId = ids.first == user?.id ? ids.last : ids.first;
        final allUsers = LocalStorageService.getAllUsers();
        final other = allUsers.where((a) => a.id == otherId).firstOrNull;

        return ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.vertForet.withValues(alpha: 0.1),
            child: Text(
              other != null
                  ? '${other.prenom.isNotEmpty ? other.prenom[0] : '?'}${other.nom.isNotEmpty ? other.nom[0] : '?'}'
                  : '??',
              style: const TextStyle(color: AppColors.vertForet),
            ),
          ),
          title: Text(
            other != null ? '${other.prenom} ${other.nom}'.trim() : 'Utilisateur #$otherId',
            style: TextStyle(fontWeight: unread > 0 ? FontWeight.bold : FontWeight.normal),
          ),
          subtitle: Text(
            c['lastMessage'] as String,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: unread > 0
              ? Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.rouge,
                    shape: BoxShape.circle,
                  ),
                  child: Text('$unread',
                      style: const TextStyle(color: AppColors.blanc, fontSize: 11)),
                )
              : Text(
                  _formatTime(c['lastTime'] as DateTime),
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
          onTap: () => context.push('/chat', extra: convId),
        );
      },
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month}';
  }
}

class _NewConversationButton extends StatelessWidget {
  final UserModel user;
  final ChatProvider chat;

  const _NewConversationButton({required this.user, required this.chat});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _startConversation(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.vertForet.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.vertForet.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.person_add, color: AppColors.vertForet),
            const SizedBox(width: 12),
            Text(
              user.role == 'agriculteur'
                  ? 'Contacter votre agent'
                  : 'Nouvelle conversation',
              style: const TextStyle(color: AppColors.vertForet, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _startConversation(BuildContext context) {
    final allUsers = LocalStorageService.getAllUsers();
    final agents = allUsers.where((u) => u.role == 'agent_terrain').toList();
    final farmers = allUsers.where((u) => u.role == 'agriculteur').toList();

    final list = user.role == 'agriculteur' ? agents : farmers;

    if (list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(user.role == 'agriculteur'
              ? 'Aucun agent de terrain disponible'
              : 'Aucun agriculteur disponible'),
          backgroundColor: AppColors.orange,
        ),
      );
      return;
    }

    if (list.length == 1) {
      final convId = chat.conversationIdFor(user, list.first);
      context.push('/chat', extra: convId);
      return;
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user.role == 'agriculteur'
                  ? 'Choisir un agent'
                  : 'Choisir un agriculteur',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...list.map((contact) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.vertForet.withValues(alpha: 0.1),
                    child: Text(
                      '${contact.prenom.isNotEmpty ? contact.prenom[0] : '?'}${contact.nom.isNotEmpty ? contact.nom[0] : '?'}',
                      style: const TextStyle(color: AppColors.vertForet),
                    ),
                  ),
                  title: Text('${contact.prenom} ${contact.nom}'.trim()),
                  subtitle: Text(contact.telephone),
                  onTap: () {
                    Navigator.pop(ctx);
                    final convId = chat.conversationIdFor(user, contact);
                    context.push('/chat', extra: convId);
                  },
                )),
          ],
        ),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String conversationId;
  const ChatScreen({super.key, required this.conversationId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  String _chatTheme = 'classic';
  bool _soundEnabled = true;

  @override
  void initState() {
    super.initState();
    _chatTheme = LocalStorageService.getChatTheme();
    _soundEnabled = LocalStorageService.getChatSoundEnabled();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().markAsRead(widget.conversationId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    context.read<ChatProvider>().sendMessage(
          conversationId: widget.conversationId,
          senderId: user.id,
          senderName: '${user.prenom} ${user.nom}'.trim(),
          senderRole: user.role,
          text: text,
        );
    _controller.clear();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Paramètres du chat',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Text('Thème des bulles',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _themeChip('classic', 'Classique', setSheetState),
                  _themeChip('dark', 'Sombre', setSheetState),
                  _themeChip('colorful', 'Coloré', setSheetState),
                ],
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Son de notification'),
                subtitle: const Text('Jouer un son à la réception d\'un message'),
                value: _soundEnabled,
                onChanged: (val) {
                  setSheetState(() => _soundEnabled = val);
                  LocalStorageService.setChatSoundEnabled(val);
                },
                activeColor: AppColors.vertForet,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeChip(String value, String label, void Function(void Function()) setSheetState) {
    final selected = _chatTheme == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        setSheetState(() => _chatTheme = value);
        LocalStorageService.setChatTheme(value);
        setState(() {});
      },
      selectedColor: AppColors.vertForet.withValues(alpha: 0.2),
      backgroundColor: AppColors.grisClaire,
    );
  }

  Color _bubbleColor(bool isMe) {
    switch (_chatTheme) {
      case 'dark':
        return isMe ? const Color(0xFF1B1B1B) : const Color(0xFF2D2D2D);
      case 'colorful':
        return isMe ? AppColors.vertCroissance : AppColors.or.withValues(alpha: 0.15);
      default:
        return isMe ? AppColors.vertForet : AppColors.textSecondary.withValues(alpha: 0.1);
    }
  }

  Color _bubbleTextColor(bool isMe) {
    switch (_chatTheme) {
      case 'dark':
        return AppColors.blanc;
      case 'colorful':
        return isMe ? AppColors.blanc : AppColors.textPrimary;
      default:
        return isMe ? AppColors.blanc : AppColors.textPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<ChatProvider>().getConversation(widget.conversationId);
    final auth = context.watch<AuthProvider>();
    final userId = auth.currentUser?.id;
    final ids = widget.conversationId.split('_');
    final otherId = ids.first == userId ? ids.last : ids.first;
    final allUsers = LocalStorageService.getAllUsers();
    final other = allUsers.where((u) => u.id == otherId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(other != null ? '${other.prenom} ${other.nom}'.trim() : 'Chat'),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Paramètres',
            onPressed: _openSettings,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              context.read<AuthProvider>().logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chat, size: 48, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text('Envoyez votre premier message',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (_, i) {
                      final msg = messages[i];
                      final isMe = msg.senderId == userId;
                      return _MessageBubble(
                        message: msg,
                        isMe: isMe,
                        bubbleColor: _bubbleColor(isMe),
                        textColor: _bubbleTextColor(isMe),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.blanc,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Votre message...',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: AppColors.vertForet.withValues(alpha: 0.3)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(color: AppColors.vertForet.withValues(alpha: 0.2)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.vertForet, width: 2),
                        ),
                        filled: true,
                        fillColor: AppColors.blanc,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.vertForet,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: AppColors.blanc, size: 18),
                      onPressed: _sendMessage,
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

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final Color bubbleColor;
  final Color textColor;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.bubbleColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  message.senderName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: textColor.withValues(alpha: 0.8),
                  ),
                ),
              ),
            Text(
              message.text,
              style: TextStyle(
                color: textColor,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatMsgTime(message.timestamp),
              style: TextStyle(
                fontSize: 10,
                color: textColor.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatMsgTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
