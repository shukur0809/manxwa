import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ManhwaController extends GetxController {
  final supabase = Supabase.instance.client;
  
  final manhwas = <Map<String, dynamic>>[].obs;
  final filteredManhwas = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final searchQuery = ''.obs;
  final isSearching = false.obs;
  final TextEditingController searchController = TextEditingController();
  
  @override
  void onInit() {
    super.onInit();
    fetchManhwas();
  }
  
  Future<void> fetchManhwas() async {
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      final response = await supabase
          .from('manhwas')
          .select('*, chapters(*)')
          .order('created_at', ascending: false);
      
      manhwas.value = List<Map<String, dynamic>>.from(response);
      filteredManhwas.value = manhwas;
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Yuklanmadi: ${e.toString()}';
    }
  }
  
  void searchManhwa(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredManhwas.value = manhwas;
    } else {
      filteredManhwas.value = manhwas.where((manhwa) {
        final title = (manhwa['title'] ?? '').toString().toLowerCase();
        final author = (manhwa['author'] ?? '').toString().toLowerCase();
        final genre = (manhwa['genre'] ?? '').toString().toLowerCase();
        final searchLower = query.toLowerCase();
        
        return title.contains(searchLower) || 
               author.contains(searchLower) || 
               genre.contains(searchLower);
      }).toList();
    }
  }
  
  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      searchController.clear();
      searchQuery.value = '';
      filteredManhwas.value = manhwas;
    }
  }
  
  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}