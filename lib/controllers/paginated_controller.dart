import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'base_controller.dart';

abstract class PaginatedController<T> extends BaseController {
  final RxBool isLoading = false.obs;
  final RxBool isLastPage = false.obs;
  final ScrollController scrollController = ScrollController();
  var currentPage = 1.obs;

  PaginatedController() {
    scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
      loadMore();
    }
  }

  @override
  void onReady() {
    fetch();
    super.onReady();
  }

  @override
  void onClose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    super.onClose();
  }

  Future<void> loadMore() async {
    if (!isLoading.value && !isLastPage.value) {
      currentPage.value++;
      await fetch();
    }
  }

  Future<void> refreshPage() async {
    currentPage.value = 1;
    isLastPage.value = false;
    await fetch();
  }

  Future<void> fetch();
}
