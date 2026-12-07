import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:testing/features/home/models/chat_message.dart';

const Color _ink = Color(0xFF1E293B);
const Color _violet = Color(0xFF9333EA);
const Color _deepViolet = Color(0xFF7E22CE);

/// Circular purple sparkle avatar shown beside assistant messages.
class AiAvatar extends StatelessWidget {
  const AiAvatar({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFA855F7), Color(0xFF7E22CE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: _violet.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        size: size * 0.55,
        color: Colors.white,
      ),
    );
  }
}

/// Frosted-glass card comparing store prices for one product.
class GlassResultCard extends StatelessWidget {
  const GlassResultCard({
    super.key,
    required this.result,
    required this.onView,
    required this.onCopy,
    required this.onShare,
    required this.onRegenerate,
  });

  final ProductResult result;
  final ValueChanged<StoreOffer> onView;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    result.productName,
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _ink,
                      height: 1.25,
                    ),
                  ),
                  const _BestDealBadge(),
                ],
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < result.offers.length; i++)
                _StoreRow(
                  offer: result.offers[i],
                  isCheapest: i == 0,
                  onView: () => onView(result.offers[i]),
                ),
              const SizedBox(height: 4),
              Divider(height: 1, color: _ink.withValues(alpha: 0.08)),
              const SizedBox(height: 2),
              Row(
                children: [
                  _FooterIcon(
                    icon: Icons.copy_rounded,
                    tooltip: 'Copy',
                    onPressed: onCopy,
                  ),
                  _FooterIcon(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'Share',
                    onPressed: onShare,
                  ),
                  _FooterIcon(
                    icon: Icons.refresh_rounded,
                    tooltip: 'Regenerate',
                    onPressed: onRegenerate,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BestDealBadge extends StatelessWidget {
  const _BestDealBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _violet.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        '✨ Best Deal Found',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _deepViolet,
        ),
      ),
    );
  }
}

class _StoreRow extends StatelessWidget {
  const _StoreRow({
    required this.offer,
    required this.isCheapest,
    required this.onView,
  });

  final StoreOffer offer;
  final bool isCheapest;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isCheapest
            ? _violet.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (isCheapest)
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(right: 6),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _violet,
              ),
            ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.storeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: isCheapest ? FontWeight.w600 : FontWeight.w500,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  offer.priceText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.5,
                    fontWeight: isCheapest ? FontWeight.bold : FontWeight.w600,
                    color: isCheapest ? _deepViolet : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _ViewButton(onTap: onView),
        ],
      ),
    );
  }
}

class _ViewButton extends StatelessWidget {
  const _ViewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFA855F7), Color(0xFF7E22CE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: _violet.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Text(
            'View',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterIcon extends StatelessWidget {
  const _FooterIcon({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 18, color: const Color(0xFF7C6F8F)),
      tooltip: tooltip,
      splashRadius: 18,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    );
  }
}
