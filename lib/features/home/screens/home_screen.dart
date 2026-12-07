import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:testing/core/providers.dart';
import 'package:testing/features/home/models/chat_message.dart';
import 'package:testing/features/home/widgets/glass_result_card.dart';

const Color _ink = Color(0xFF1E293B);
const Color _muted = Color(0xFF475569);
const Color _violet = Color(0xFF9333EA);

/// Product scanner screen.
///
/// Starts as a welcome view and turns into an interactive chat conversation as
/// soon as the user sends an image, text, or the sample scan.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const String _sampleProduct = 'Sony WH-1000XM5 Wireless Headphones';

  static const List<String> _suggestions = [
    '🚚 Free delivery?',
    '⭐ Check reviews',
    '🔄 Cheaper alternatives',
  ];

  final List<ChatMessage> _messages = [];
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  bool _sendEnabled = false;
  bool _isThinking = false;

  /// Incremented on "New Scan" so stale delayed replies are dropped.
  int _session = 0;

  bool get _isChat => _messages.isNotEmpty;

  bool get _showSuggestions {
    if (_messages.isEmpty) return false;
    final last = _messages.last;
    return last.author == ChatAuthor.ai && last.result != null;
  }

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_handleInputChanged);
  }

  @override
  void dispose() {
    _inputController
      ..removeListener(_handleInputChanged)
      ..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleInputChanged() {
    final enabled = _inputController.text.trim().isNotEmpty;
    if (enabled == _sendEnabled) return;
    setState(() => _sendEnabled = enabled);
  }

  @override
  Widget build(BuildContext context) {
    // The Scaffold no longer resizes with the keyboard, so the column is
    // lifted by the keyboard inset instead and the gradient stays full-screen.
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        appBar: _isChat ? _buildChatAppBar() : null,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ---- Pastel mesh gradient background (edge-to-edge) ----
            const _PastelMeshBackground(),
            SafeArea(
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(bottom: keyboardInset),
                child: Column(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final offset = Tween<Offset>(
                            begin: const Offset(0, 0.03),
                            end: Offset.zero,
                          ).animate(animation);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: offset,
                              child: child,
                            ),
                          );
                        },
                        child: _isChat
                            ? _buildChatView(key: const ValueKey('chat'))
                            : _buildWelcomeView(key: const ValueKey('welcome')),
                      ),
                    ),
                    _buildInputBar(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // App bar (chat mode only)
  // ---------------------------------------------------------------------------

  PreferredSizeWidget _buildChatAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleSpacing: 20,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 20, color: _violet),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'PriceEye',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton.icon(
          onPressed: _startNewScan,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('New Scan'),
          style: TextButton.styleFrom(
            foregroundColor: _violet,
            textStyle: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Welcome view
  // ---------------------------------------------------------------------------

  Widget _buildWelcomeView({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      physics: const ClampingScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBrandHeader(context),
              const SizedBox(height: 40),
              _buildActionHierarchy(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader(BuildContext context) {
    return Column(
      children: [
        ClipOval(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Image.asset(
                'assets/logo.png',
                width: 48,
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.auto_awesome_rounded,
                  size: 42,
                  color: _violet,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Scan any product,\nfind the best price instantly',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _ink,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildActionHierarchy(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildPrimaryActionCard(
                icon: Icons.camera_alt_rounded,
                label: 'Take Photo',
                onTap: () => _pickImage(ImageSource.camera),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildGlassActionCard(
                icon: Icons.upload_file_outlined,
                label: 'Upload Image',
                onTap: () => _pickImage(ImageSource.gallery),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: _onSampleScan,
          icon: const Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: _violet,
          ),
          label: const Text(
            'Try a Sample Scan',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _violet,
            ),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFA855F7), Color(0xFF7E22CE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA855F7).withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 10),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 32, color: Colors.white),
                const SizedBox(height: 10),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassActionCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.8),
              width: 1.5,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 32, color: _ink),
                    const SizedBox(height: 10),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Chat view
  // ---------------------------------------------------------------------------

  Widget _buildChatView({Key? key}) {
    return ListView(
      key: key,
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, kToolbarHeight + 12, 16, 16),
      physics: const ClampingScrollPhysics(),
      children: [
        for (final message in _messages) _buildMessage(message),
        if (_showSuggestions) _buildSuggestions(),
      ],
    );
  }

  Widget _buildMessage(ChatMessage message) {
    if (message.author == ChatAuthor.user) return _buildUserMessage(message);
    if (message.isLoading) return _buildThinkingMessage();
    if (message.result != null) return _buildAiResult(message);
    return _buildAiText(message);
  }

  Widget _buildUserMessage(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (message.hasImage) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 220,
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Image.memory(message.imageBytes!, fit: BoxFit.cover),
                  ),
                ),
                if (message.text != null && message.text!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  _buildPurpleBubble(message.text!),
                ],
              ] else if (message.text != null && message.text!.isNotEmpty)
                _buildPurpleBubble(message.text!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPurpleBubble(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _violet,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(6),
        ),
        boxShadow: [
          BoxShadow(
            color: _violet.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 13.5,
          height: 1.35,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildThinkingMessage() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiAvatar(),
          const SizedBox(width: 10),
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(_violet),
                        ),
                      ),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Checking prices across stores…',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.5,
                            color: _muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiText(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiAvatar(),
          const SizedBox(width: 10),
          Flexible(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    message.text ?? '',
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.5,
                      height: 1.4,
                      color: _ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiResult(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AiAvatar(),
          const SizedBox(width: 10),
          Expanded(
            child: GlassResultCard(
              result: message.result!,
              onView: _openOffer,
              onCopy: () => _copyResult(message.result!),
              onShare: () => _shareResult(message.result!),
              onRegenerate: () => _regenerate(message),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.only(left: 42, bottom: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < _suggestions.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _SuggestionChip(
                label: _suggestions[i],
                onTap: () => _sendText(_suggestions[i], isFollowUp: true),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Persistent input bar
  // ---------------------------------------------------------------------------

  Widget _buildInputBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _inputController,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendText,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 14,
                color: _ink,
              ),
              decoration: InputDecoration(
                hintText: _isChat
                    ? 'Ask a follow-up or scan another product…'
                    : 'Or paste product name...',
                hintStyle: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  color: Color(0xFF64748B),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Material(
                    color: _violet.withValues(alpha: 0.12),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _showImageSourceSheet,
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: Icon(
                            Icons.add_a_photo_outlined,
                            size: 19,
                            color: _violet,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Material(
                    color: _sendEnabled
                        ? _violet
                        : _violet.withValues(alpha: 0.4),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _sendEnabled
                          ? () => _sendText(_inputController.text)
                          : null,
                      child: const SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Chat flow
  // ---------------------------------------------------------------------------

  void _startNewScan() {
    _session++;
    FocusScope.of(context).unfocus();
    _inputController.clear();
    setState(() {
      _messages.clear();
      _isThinking = false;
    });
  }

  void _onSampleScan() {
    _startResultFlow(
      userText: 'Try a sample scan',
      productName: _sampleProduct,
    );
  }

  void _sendText(String raw, {bool isFollowUp = false}) {
    final text = raw.trim();
    if (text.isEmpty || _isThinking) return;
    _inputController.clear();

    if (isFollowUp) {
      _startFollowUpFlow(text);
      return;
    }

    _startResultFlow(userText: text, productName: text);
  }

  void _startResultFlow({
    Uint8List? imageBytes,
    String? userText,
    required String productName,
  }) {
    if (_isThinking) return;
    final session = _session;

    setState(() {
      _isThinking = true;
      _messages.add(ChatMessage.user(text: userText, imageBytes: imageBytes));
      _messages.add(const ChatMessage.loading());
    });
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted || session != _session) return;
      setState(() {
        _isThinking = false;
        _replaceLoadingWith(ChatMessage.ai(result: _demoResult(productName)));
      });
      _scrollToBottom();
    });
  }

  void _startFollowUpFlow(String text) {
    final session = _session;

    setState(() {
      _isThinking = true;
      _messages.add(ChatMessage.user(text: text));
      _messages.add(const ChatMessage.loading());
    });
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || session != _session) return;
      setState(() {
        _isThinking = false;
        _replaceLoadingWith(ChatMessage.ai(text: _followUpAnswer(text)));
      });
      _scrollToBottom();
    });
  }

  void _regenerate(ChatMessage message) {
    if (_isThinking) return;
    final index = _messages.indexOf(message);
    if (index == -1 || message.result == null) return;

    final session = _session;
    final previousResult = message.result!;

    setState(() {
      _isThinking = true;
      _messages[index] = const ChatMessage.loading();
    });
    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted || session != _session) return;
      setState(() {
        _isThinking = false;
        if (index < _messages.length) {
          _messages[index] = ChatMessage.ai(result: previousResult);
        }
      });
      _scrollToBottom();
    });
  }

  void _replaceLoadingWith(ChatMessage message) {
    final index = _messages.lastIndexWhere((m) => m.isLoading);
    if (index == -1) {
      _messages.add(message);
    } else {
      _messages[index] = message;
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Images
  // ---------------------------------------------------------------------------

  Future<void> _pickImage(ImageSource source) async {
    final sourceLabel = source == ImageSource.camera
        ? 'camera'
        : 'photo library';

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );

      if (image == null) {
        _showMessage('No image selected.');
        return;
      }

      final bytes = await image.readAsBytes();
      if (!mounted) return;

      ref.read(imagePickerProvider.notifier).state = (image, image.path);
      _startResultFlow(
        imageBytes: bytes,
        userText: 'Find best price for this product',
        productName: _sampleProduct,
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(
        'Could not open the $sourceLabel: ${error.message ?? error.code}',
      );
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not open the $sourceLabel. Please try again.');
    }
  }

  Future<void> _showImageSourceSheet() async {
    FocusScope.of(context).unfocus();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: _violet),
                title: const Text(
                  'Take Photo',
                  style: TextStyle(fontFamily: 'PlusJakartaSans'),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: _violet,
                ),
                title: const Text(
                  'Choose from Library',
                  style: TextStyle(fontFamily: 'PlusJakartaSans'),
                ),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );

    if (source != null) {
      await _pickImage(source);
    }
  }

  // ---------------------------------------------------------------------------
  // Result actions
  // ---------------------------------------------------------------------------

  Future<void> _openOffer(StoreOffer offer) async {
    final uri = Uri.tryParse(offer.url);
    if (uri == null) return;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw StateError('Could not launch ${offer.url}');
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not open ${offer.storeName}.');
    }
  }

  Future<void> _copyResult(ProductResult result) async {
    final cheapest = result.cheapest;
    await Clipboard.setData(
      ClipboardData(
        text:
            '${result.productName} — ${cheapest.priceText} at '
            '${cheapest.storeName} (PriceEye)',
      ),
    );
    if (!mounted) return;
    _showMessage('Copied to clipboard.');
  }

  Future<void> _shareResult(ProductResult result) async {
    final cheapest = result.cheapest;
    await Clipboard.setData(
      ClipboardData(
        text:
            '${result.productName} — ${cheapest.priceText} at '
            '${cheapest.storeName}. ${cheapest.url}',
      ),
    );
    if (!mounted) return;
    _showMessage('Share link copied — paste it anywhere.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // Demo data
  // ---------------------------------------------------------------------------

  ProductResult _demoResult(String productName) {
    final name = productName.trim().isEmpty
        ? _sampleProduct
        : productName.trim();

    return ProductResult(
      productName: name,
      offers: const [
        StoreOffer(
          storeName: 'Shop.com.mm',
          priceText: '1,850,000 MMK',
          url: 'https://shop.com.mm/',
        ),
        StoreOffer(
          storeName: 'City Mall Online',
          priceText: '1,920,000 MMK',
          url: 'https://citymall.com.mm/',
        ),
        StoreOffer(
          storeName: 'Official Store',
          priceText: '1,980,000 MMK',
          url: 'https://www.sony.com.mm/',
        ),
      ],
    );
  }

  String _followUpAnswer(String text) {
    final lower = text.toLowerCase();

    if (lower.contains('delivery')) {
      return 'Shop.com.mm includes free delivery in Yangon within 2–3 days. '
          'City Mall Online adds a small delivery fee but can deliver next day.';
    }
    if (lower.contains('review')) {
      return 'This model scores 4.7/5 across 1,200+ verified reviews. Buyers '
          'highlight the noise cancelling and comfort; a few mention the case '
          'is bulky.';
    }
    if (lower.contains('cheaper') || lower.contains('alternative')) {
      return 'The best price above is from Shop.com.mm. For a lower budget, '
          'look at the previous generation or a certified refurbished unit.';
    }
    return 'I compared the three stores above. Shop.com.mm has the lowest '
        'verified price right now.';
  }
}

// -----------------------------------------------------------------------------
// Suggestion chip
// -----------------------------------------------------------------------------

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.white.withValues(alpha: 0.6),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Background
// -----------------------------------------------------------------------------

/// Clean off-white base with heavily blurred lavender, peach and purple glows.
class _PastelMeshBackground extends StatelessWidget {
  const _PastelMeshBackground();

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final baseBlob = width < 380 ? 320.0 : width * 0.85;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Base tint runs edge-to-edge so the area behind the status
                // bar, the navigation bar and the keyboard never shows white.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFF7F3FF),
                        Color(0xFFFAFAFA),
                        Color(0xFFFFF4EC),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                // Top-center/top-left lavender-violet glow.
                Positioned(
                  top: -baseBlob * 0.5,
                  left: -baseBlob * 0.2,
                  child: _GlowBlob(
                    size: baseBlob,
                    color: const Color(0xFFC084FC).withValues(alpha: 0.3),
                  ),
                ),
                // Bottom-right warm peach glow; runs past the bottom edge so it
                // fades in smoothly all the way down.
                Positioned(
                  bottom: -50,
                  right: -baseBlob * 0.35,
                  child: _GlowBlob(
                    size: baseBlob * 1.1,
                    color: const Color(0xFFFDBA74).withValues(alpha: 0.25),
                  ),
                ),
                // Bottom-center soft purple tint; also runs past the bottom.
                Positioned(
                  bottom: -50,
                  left: width * 0.1,
                  child: _GlowBlob(
                    size: baseBlob,
                    color: const Color(0xFFA855F7).withValues(alpha: 0.2),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A circular color blob softened with a heavy gaussian blur.
class _GlowBlob extends StatelessWidget {
  const _GlowBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 70, sigmaY: 70),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
