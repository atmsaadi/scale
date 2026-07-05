import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:scale/core/theme/app_colors.dart';
import 'package:scale/core/theme/app_text_styles.dart';
import 'package:scale/core/theme/app_dimensions.dart';
import 'package:scale/shared/widgets/scale_app_bar.dart';
import 'package:scale/shared/widgets/scale_button.dart';
import '../providers/order_providers.dart';

class OrderDetailPage extends ConsumerWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderByIdProvider(orderId));

    if (order == null) {
      return const Scaffold(
        appBar: ScaleAppBar(title: 'Détail commande'),
        body: Center(child: Text('Commande introuvable')),
      );
    }

    return Scaffold(
      appBar: ScaleAppBar(
        showBackButton: true, 
        title: 'Commande #2548',
        subtitle: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              order.status,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // CLIENT Section
                  _buildSectionHeader(context, 'CLIENT'),
                  _buildClientCard(order),
                  const SizedBox(height: 24),

                  // PRODUITS Section
                  _buildSectionHeader(context, 'PRODUITS'),
                  _buildProductCard(order),
                  const SizedBox(height: 24),

                  // RÉSUMÉ FINANCIER Section
                  _buildSectionHeader(context, 'RÉSUMÉ FINANCIER'),
                  _buildFinancialCard(order),
                  const SizedBox(height: 24),

                  // INFORMATIONS Section
                  _buildSectionHeader(context, 'INFORMATIONS'),
                  _buildInfoCard(order),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          
          // Bottom Actions
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleButton(
                  text: 'Confirmer la commande',
                  onPressed: () {},
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Annuler la commande',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Color(0xFF64748B),
              letterSpacing: 1.2,
            ),
          ),
          const Icon(Icons.help_outline_rounded, size: 16, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }

  Widget _buildClientCard(dynamic order) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(order.customerName, style: AppTextStyles.h1.copyWith(fontSize: 26, letterSpacing: -0.5)),
          const SizedBox(height: 8),
          Text(order.customerPhone, style: const TextStyle(fontSize: 16, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(
            order.customerAddress,
            style: const TextStyle(fontSize: 14, color: Color(0xFF94A3B8), fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.phone_outlined,
                  label: 'Appeler',
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'WhatsApp',
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(dynamic order) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
              image: order.productImageUrl != null
                  ? DecorationImage(image: NetworkImage(order.productImageUrl!), fit: BoxFit.cover)
                  : null,
            ),
            child: order.productImageUrl == null
                ? const Icon(Icons.shopping_bag_outlined, color: Color(0xFF94A3B8), size: 30)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: -0.3)),
                const SizedBox(height: 4),
                Text(order.variantDetails ?? '', style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Text(
                  'x${order.quantity} • ${order.unitPrice.toStringAsFixed(0)} DA',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
          Text(
            '${order.subtotal.toStringAsFixed(0)} DA',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialCard(dynamic order) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          _buildFinancialRow('Sous-total', '${order.subtotal.toStringAsFixed(0)} DA'),
          const SizedBox(height: 16),
          _buildFinancialRow('Livraison', '${order.deliveryFee.toStringAsFixed(0)} DA'),
          const SizedBox(height: 16),
          _buildFinancialRow('Remise', '-${order.discount.toStringAsFixed(0)} DA', color: const Color(0xFFEF4444)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total à payer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF64748B))),
              Text(
                '${order.totalPrice.toStringAsFixed(0)} DA',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 28, color: Color(0xFF0F172A), letterSpacing: -1),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(dynamic order) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildInfoItem('Mode de paiement', order.paymentMethod)),
              Expanded(child: _buildStatusItem('Statut', order.status)),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(child: _buildInfoItem('Date', DateFormat('dd MMMM yyyy', 'fr').format(order.createdAt))),
              Expanded(child: _buildInfoItem('Heure', DateFormat('HH:mm').format(order.createdAt))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500, fontSize: 15)),
        Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: color ?? const Color(0xFF0F172A), fontSize: 15)),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A))),
      ],
    );
  }

  Widget _buildStatusItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.2)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value.toUpperCase(),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 1),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return Material(
      color: const Color(0xFFF8FAFC),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: const Color(0xFF0F172A)),
              const SizedBox(width: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF0F172A))),
            ],
          ),
        ),
      ),
    );
  }
}
