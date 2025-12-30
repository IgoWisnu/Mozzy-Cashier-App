import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/cart_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/models/order_model.dart';

/// Payment modal for checkout
class PaymentModal extends StatefulWidget {
  final CartController controller;

  const PaymentModal({super.key, required this.controller});

  @override
  State<PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends State<PaymentModal> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.controller.total.toStringAsFixed(0);
    widget.controller.setAmountPaid(widget.controller.total);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _customerNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildOrderSummary(),
                    const SizedBox(height: 20),
                    _buildPaymentMethods(),
                    const SizedBox(height: 20),
                    _buildAmountInput(),
                    const SizedBox(height: 16),
                    _buildQuickAmounts(),
                    const SizedBox(height: 20),
                    _buildChangeDisplay(),
                    const SizedBox(height: 20),
                    _buildOptionalFields(),
                  ],
                ),
              ),
            ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          const Icon(Icons.payment_rounded, color: Colors.white),
          const SizedBox(width: 12),
          const Text(
            'Payment',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Get.back(),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            _buildSummaryRow('Subtotal', widget.controller.formattedSubtotal),
            if (widget.controller.discount > 0)
              _buildSummaryRow(
                'Discount',
                '-${widget.controller.formattedDiscount}',
                color: AppColors.error,
              ),
            _buildSummaryRow('Tax (10%)', widget.controller.formattedTax),
            const Divider(height: 16),
            _buildSummaryRow(
              'Total',
              widget.controller.formattedTotal,
              isBold: true,
              fontSize: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
    double fontSize = 14,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        Obx(
          () => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PaymentMethod.values.map((method) {
              final isSelected =
                  widget.controller.selectedPaymentMethod.value == method;
              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPaymentIcon(method),
                      size: 18,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(_getPaymentLabel(method)),
                  ],
                ),
                selected: isSelected,
                onSelected: (_) => widget.controller.setPaymentMethod(method),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountInput() {
    return Obx(() {
      final isCash =
          widget.controller.selectedPaymentMethod.value == PaymentMethod.cash;
      if (!isCash) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Amount Paid',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              final amount = double.tryParse(value) ?? 0;
              widget.controller.setAmountPaid(amount);
            },
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixText: 'Rp ',
              prefixStyle: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildQuickAmounts() {
    return Obx(() {
      final isCash =
          widget.controller.selectedPaymentMethod.value == PaymentMethod.cash;
      if (!isCash) return const SizedBox.shrink();

      final total = widget.controller.total;
      final quickAmounts = _getQuickAmounts(total);

      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: quickAmounts.map((amount) {
          return OutlinedButton(
            onPressed: () {
              _amountController.text = amount.toStringAsFixed(0);
              widget.controller.setAmountPaid(amount);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: Text(CurrencyFormatter.formatCompact(amount)),
          );
        }).toList(),
      );
    });
  }

  Widget _buildChangeDisplay() {
    return Obx(() {
      final isCash =
          widget.controller.selectedPaymentMethod.value == PaymentMethod.cash;
      if (!isCash) return const SizedBox.shrink();

      final change = widget.controller.change;
      final isValid =
          widget.controller.amountPaid.value >= widget.controller.total;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isValid
              ? AppColors.accent.withOpacity(0.1)
              : AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isValid ? AppColors.accent : AppColors.error,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Change',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isValid ? AppColors.accent : AppColors.error,
              ),
            ),
            Text(
              isValid ? CurrencyFormatter.format(change) : 'Insufficient',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isValid ? AppColors.accent : AppColors.error,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildOptionalFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _customerNameController,
          decoration: InputDecoration(
            labelText: 'Customer Name (Optional)',
            prefixIcon: const Icon(Icons.person_outline_rounded),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (value) => widget.controller.customerName.value = value,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'Notes (Optional)',
            prefixIcon: const Icon(Icons.note_outlined),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (value) => widget.controller.globalNotes.value = value,
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton.secondary(
              text: 'Cancel',
              onPressed: () => Get.back(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Obx(
              () => AppButton.success(
                text: 'Complete Order',
                icon: Icons.check_rounded,
                onPressed: widget.controller.isValidForCheckout
                    ? () async {
                        final order = await widget.controller.checkout();
                        if (order != null) {
                          Get.back();
                          _showReceiptDialog(order);
                        }
                      }
                    : null,
                isLoading: widget.controller.isLoading.value,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showReceiptDialog(OrderModel order) {
    Get.defaultDialog(
      title: 'Order Complete!',
      middleText:
          'Order #${order.orderNumber} has been created.\n'
          'Total: ${CurrencyFormatter.format(order.total)}',
      textConfirm: 'Print Receipt',
      textCancel: 'Close',
      confirmTextColor: Colors.white,
      onConfirm: () {
        // TODO: Implement print receipt
        Get.back();
      },
    );
  }

  IconData _getPaymentIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.payments_rounded;
      case PaymentMethod.card:
        return Icons.credit_card_rounded;
      case PaymentMethod.qris:
        return Icons.qr_code_rounded;
      case PaymentMethod.transfer:
        return Icons.account_balance_rounded;
    }
  }

  String _getPaymentLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.qris:
        return 'QRIS';
      case PaymentMethod.transfer:
        return 'Transfer';
    }
  }

  List<double> _getQuickAmounts(double total) {
    // 1. Uang Pas (Wajib ada)
    Set<double> suggestions = {total};

    // 2. Pembulatan ke 10.000 terdekat (untuk pecahan 10rb/20rb)
    // Contoh: 12.500 -> 20.000
    double ceil10k = ((total / 10000).ceil() * 10000).toDouble();
    suggestions.add(ceil10k);
    suggestions.add(ceil10k + 10000); // Opsi cadangan +10rb

    // 3. Pembulatan ke 50.000 terdekat (Uang Biru)
    // Contoh: 65.000 -> 100.000 (tapi orang sering bayar pakai 50+20)
    // Jadi kita ambil kelipatan 50rb
    double ceil50k = ((total / 50000).ceil() * 50000).toDouble();
    if (ceil50k > total) suggestions.add(ceil50k);

    // 4. Pembulatan ke 100.000 terdekat (Uang Merah)
    double ceil100k = ((total / 100000).ceil() * 100000).toDouble();
    if (ceil100k > total) suggestions.add(ceil100k);

    // 5. Sortir dan Filter
    // Filter: Pastikan tidak ada saran yang lebih kecil dari total (kecuali uang pas jika float issue)
    // tapi karena kita pakai ceil, harusnya aman.
    return suggestions.where((amount) => amount >= total).toList()..sort();
  }
}
