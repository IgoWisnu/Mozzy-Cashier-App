import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';

/// History controller for order history
class HistoryController extends GetxController {
  final OrderRepository _orderRepo = Get.find<OrderRepository>();

  final isLoading = false.obs;
  final orders = <OrderModel>[].obs;
  final selectedDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    try {
      final result = await _orderRepo.getTodayOrders();
      orders.value = result;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load orders: ${e.toString().replaceAll('Exception: ', '')}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadOrdersByDate(DateTime date) async {
    selectedDate.value = date;
    isLoading.value = true;
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final result = await _orderRepo.getOrders(
        startDate: startOfDay,
        endDate: endOfDay,
        limit: 100,
      );
      orders.value = result;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load orders');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async => loadOrders();
}
