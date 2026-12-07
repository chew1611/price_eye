import 'dart:typed_data';

/// Who authored a [ChatMessage].
enum ChatAuthor { user, ai }

/// A single shop listing shown inside a product result card.
class StoreOffer {
  const StoreOffer({
    required this.storeName,
    required this.priceText,
    required this.url,
  });

  final String storeName;
  final String priceText;
  final String url;
}

/// A product plus its store comparison, returned by the assistant.
class ProductResult {
  const ProductResult({required this.productName, required this.offers});

  final String productName;
  final List<StoreOffer> offers;

  /// Offers are always ordered cheapest first.
  StoreOffer get cheapest => offers.first;
}

/// One bubble in the scan conversation.
class ChatMessage {
  const ChatMessage.user({this.text, this.imageBytes})
    : author = ChatAuthor.user,
      result = null,
      isLoading = false;

  const ChatMessage.ai({this.text, this.result})
    : author = ChatAuthor.ai,
      imageBytes = null,
      isLoading = false;

  const ChatMessage.loading()
    : author = ChatAuthor.ai,
      text = null,
      imageBytes = null,
      result = null,
      isLoading = true;

  final ChatAuthor author;
  final String? text;
  final Uint8List? imageBytes;
  final ProductResult? result;
  final bool isLoading;

  bool get hasImage => imageBytes != null;
}
