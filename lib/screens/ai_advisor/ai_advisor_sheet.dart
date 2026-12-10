import 'package:material_ui/material_ui.dart';

import '../../models/product.dart';
import '../../services/gemini_advisor_service.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animations.dart';
import '../../widgets/iphone_device_graphic.dart';
import '../../widgets/topographic_header.dart';
import '../product_detail/product_detail_screen.dart';

Future<void> showAiAdvisorSheet(
  BuildContext context,
  TrivaStoreState appState, {
  String? initialPrompt,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        _AiAdvisorSheet(appState: appState, initialPrompt: initialPrompt),
  );
}

class _ChatMessage {
  const _ChatMessage({
    required this.isUser,
    required this.text,
    this.recommendations = const [],
    this.isLiveGemini = false,
  });

  final bool isUser;
  final String text;
  final List<IPhoneProduct> recommendations;
  final bool isLiveGemini;
}

class _AiAdvisorSheet extends StatefulWidget {
  const _AiAdvisorSheet({required this.appState, this.initialPrompt});

  final TrivaStoreState appState;
  final String? initialPrompt;

  @override
  State<_AiAdvisorSheet> createState() => _AiAdvisorSheetState();
}

class _AiAdvisorSheetState extends State<_AiAdvisorSheet> {
  final _service = GeminiAdvisorService();
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [];
  String? _previousInteractionId;
  bool _isLoading = false;
  String? _errorText;

  static const List<String> _starterPrompts = [
    'Budget 7 jutaan, bagusan 13 Pro atau 14?',
    'Rekomendasi kamera Pro & baterai awet',
    'Cari iPhone 16 atau 15 kondisi like-new',
    'Metode pembayaran apa saja?',
    'Bagaimana cara lacak paket?',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(
      const _ChatMessage(
        isUser: false,
        text: 'Halo! Saya TRIVA AI, asisten belanja TRIVASTORE. Ceritakan budget, seri incaran, atau kebutuhanmu — saya bantu pilihkan unit certified terbaik. Bisa juga tanya soal pembayaran Midtrans, ongkir, atau lacak paket.',
      ),
    );
    if (widget.initialPrompt != null && widget.initialPrompt!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendMessage(widget.initialPrompt!);
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isLoading) return;

    _inputController.clear();
    setState(() {
      _errorText = null;
      _messages.add(_ChatMessage(isUser: true, text: trimmed));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await _service.askAdvisor(
        prompt: trimmed,
        apiKey: widget.appState.geminiApiKey,
        previousInteractionId: _previousInteractionId,
      );
      if (!mounted) return;
      setState(() {
        if (reply.interactionId != null) {
          _previousInteractionId = reply.interactionId;
        }
        _messages.add(
          _ChatMessage(
            isUser: false,
            text: reply.text,
            recommendations: reply.recommendedProducts,
            isLiveGemini: reply.isLiveGemini,
          ),
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = e.toString().replaceFirst('Exception: ', '');
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _showApiKeyDialog() async {
    final controller = TextEditingController(
      text: widget.appState.geminiApiKey,
    );
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Gemini API Key',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan Gemini API key untuk mengaktifkan Gemini 3.5 Flash-Lite. Kosongkan untuk memakai Demo Mode.',
              style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'AIza...',
                filled: true,
                fillColor: AppColors.inputFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlack,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (saved != null) {
      widget.appState.setGeminiApiKey(saved);
      _previousInteractionId = null;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.86;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      height: sheetHeight,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: CustomPaint(
                painter: const TopographicBackgroundPainter(lineOpacity: 0.09),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 14, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const _BotAvatar(size: 40, onDark: true),
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF34C759),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.headerDarkStart,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TRIVA AI Chat',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  widget.appState.hasGeminiApiKey
                                      ? 'Online • Live Gemini'
                                      : 'Online • Mode Demo (tap kunci untuk Gemini)',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Atur Gemini API Key',
                            onPressed: _showApiKeyDialog,
                            icon: Icon(
                              widget.appState.hasGeminiApiKey
                                  ? Icons.vpn_key_rounded
                                  : Icons.vpn_key_outlined,
                              color: widget.appState.hasGeminiApiKey
                                  ? AppColors.starAmber
                                  : Colors.white70,
                              size: 20,
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Starter prompt chips
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                itemCount: _starterPrompts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final prompt = _starterPrompts[index];
                  return ActionChip(
                    label: Text(
                      prompt,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.borderLight),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onPressed: () => _sendMessage(prompt),
                  );
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isLoading && index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: _TypingBubble(),
                      ),
                    );
                  }
                  final msg = _messages[index];
                  return FadeSlideIn(
                    key: ValueKey('msg-$index'),
                    duration: const Duration(milliseconds: 380),
                    offset: Offset(msg.isUser ? 0.15 : -0.15, 0.05),
                    child: _ChatBubble(
                      message: msg,
                      onProductTap: (product) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProductDetailScreen(
                              product: product,
                              appState: widget.appState,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            if (_errorText != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.logoutBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorText!,
                  style: const TextStyle(
                    color: AppColors.logoutText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _sendMessage,
                        decoration: InputDecoration(
                          hintText: 'Tanya rekomendasi iPhone...',
                          hintStyle: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: AppColors.inputFill,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _sendMessage(_inputController.text),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryBlack,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 22,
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
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const _BotAvatar(size: 28),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
            ),
            boxShadow: AppTheme.cardShadow,
          ),
          child: const TypingDots(),
        ),
      ],
    );
  }
}

class _BotAvatar extends StatelessWidget {
  const _BotAvatar({this.size = 28, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: onDark
              ? [
                  Colors.white.withValues(alpha: 0.22),
                  Colors.white.withValues(alpha: 0.08),
                ]
              : const [Color(0xFF3A3A3F), AppColors.primaryBlack],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        color: Colors.white,
        size: size * 0.5,
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.onProductTap});

  final _ChatMessage message;
  final ValueChanged<IPhoneProduct> onProductTap;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;

    final bubble = Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Column(
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? AppColors.primaryBlack : AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                boxShadow: isUser ? null : AppTheme.cardShadow,
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : AppColors.textPrimary,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ),
            if (message.recommendations.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...message.recommendations.map(
                (product) => GestureDetector(
                  onTap: () => onProductTap(product),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Row(
                      children: [
                        IPhoneDeviceGraphic(
                          bodyColor: product.colorValue,
                          isPro: product.isProModel,
                          hasDynamicIsland: product.hasDynamicIsland,
                          height: 46,
                          showDualView: false,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${product.grade} • Battery ${product.batteryHealth}%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatRupiah(product.price),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (isUser) return bubble;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: _BotAvatar(size: 28),
        ),
        const SizedBox(width: 8),
        Expanded(child: bubble),
      ],
    );
  }
}
