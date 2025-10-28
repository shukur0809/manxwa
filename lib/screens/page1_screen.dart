import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';

// MANHWA DETAIL SCREEN
class ManhwaDetailScreen extends StatelessWidget {
  final Map<String, dynamic> manhwa;
  
  const ManhwaDetailScreen({super.key, required this.manhwa});
  
  @override
  Widget build(BuildContext context) {
    final chapters = manhwa['chapters'] as List? ?? [];
    final searchController = Get.put(
      ChapterSearchController(chapters),
      tag: 'chapter_search_${manhwa['id']}',
    );
    
    return Scaffold(
      backgroundColor: const Color(0xFF0a0a0a),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            backgroundColor: const Color(0xFF0a0a0a),
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFff6b6b).withOpacity(0.3),
                  ),
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (manhwa['cover_image'] != null)
                    CachedNetworkImage(
                      imageUrl: manhwa['cover_image'],
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: const Color(0xFF1a1a1a),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: const Color(0xFF1a1a1a),
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          const Color(0xFF0a0a0a).withOpacity(0.5),
                          const Color(0xFF0a0a0a),
                        ],
                        stops: const [0.3, 0.7, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manhwa['title'] ?? 'Manhwa',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildInfoChip(
                        Icons.star,
                        manhwa['rating']?.toString() ?? '9.0',
                        const Color(0xFFfbbf24),
                      ),
                      _buildInfoChip(
                        Icons.person_outline,
                        manhwa['author'] ?? 'Unknown',
                        const Color(0xFF60a5fa),
                      ),
                      _buildInfoChip(
                        Icons.category_outlined,
                        manhwa['genre'] ?? 'Action',
                        const Color(0xFFa78bfa),
                      ),
                      _buildInfoChip(
                        Icons.schedule,
                        manhwa['status'] ?? 'Ongoing',
                        manhwa['status'] == 'Ongoing' 
                            ? const Color(0xFF4ade80)
                            : const Color(0xFF94a3b8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Tavsif',
                    style: TextStyle(
                      color: Color(0xFFff6b6b),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    manhwa['description'] ?? 'Tavsif yo\'q',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFFff6b6b),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Boblar',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFff6b6b).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFff6b6b).withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              '${chapters.length} bob',
                              style: const TextStyle(
                                color: Color(0xFFff6b6b),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Obx(() => IconButton(
                            icon: Icon(
                              searchController.isSearching.value 
                                  ? Icons.close_rounded 
                                  : Icons.search_rounded,
                              color: const Color(0xFFff6b6b),
                              size: 26,
                            ),
                            onPressed: searchController.toggleSearch,
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xFF1a1a1a),
                              padding: const EdgeInsets.all(8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: const Color(0xFFff6b6b).withOpacity(0.3),
                                  width: 2,
                                ),
                              ),
                            ),
                          )),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // QIDIRUV MAYDONI - CHAPTERS
          SliverToBoxAdapter(
            child: Obx(() => AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOutCubic,
              height: searchController.isSearching.value ? 80 : 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: searchController.isSearching.value ? 1.0 : 0.0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1a1a1a),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFff6b6b).withOpacity(0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFff6b6b).withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController.searchController,
                      autofocus: false,
                      onChanged: searchController.searchChapter,
                      keyboardType: TextInputType.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Bob raqami yoki nomi...',
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 15,
                        ),
                        prefixIcon: const Padding(
                          padding: EdgeInsets.all(14),
                          child: Icon(
                            Icons.search_rounded,
                            color: Color(0xFFff6b6b),
                            size: 26,
                          ),
                        ),
                        suffixIcon: searchController.searchQuery.value.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  color: Color(0xFFff6b6b),
                                  size: 24,
                                ),
                                onPressed: searchController.clearSearch,
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )),
          ),
          
          Obx(() {
            if (searchController.filteredChapters.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 80,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Bob topilmadi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Boshqa raqam yoki nom kiriting',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final chapter = searchController.filteredChapters[index];
                  return ChapterCard(
                    chapter: chapter,
                    chapterNumber: chapter['chapter_number'] ?? index + 1,
                    allChapters: chapters,
                    currentIndex: chapters.indexOf(chapter),
                    manhwa: manhwa,
                  );
                },
                childCount: searchController.filteredChapters.length,
              ),
            );
          }),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }
  
  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// CHAPTER CARD
class ChapterCard extends StatelessWidget {
  final Map<String, dynamic> chapter;
  final int chapterNumber;
  final List allChapters;
  final int currentIndex;
  final Map<String, dynamic> manhwa;
  
  const ChapterCard({
    super.key,
    required this.chapter,
    required this.chapterNumber,
    required this.allChapters,
    required this.currentIndex,
    required this.manhwa,
  });
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final imagesFolder = chapter['images_folder'];
        if (imagesFolder != null && imagesFolder.toString().isNotEmpty) {
          Get.to(() => ImageReaderScreen(
            imagesFolder: imagesFolder,
            chapterTitle: chapter['title'] ?? 'Bob $chapterNumber',
            chapterNumber: chapterNumber,
            allChapters: allChapters,
            currentIndex: currentIndex,
            manhwa: manhwa,
          ));
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1a1a1a),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.05),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFff6b6b), Color(0xFFff8787)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFff6b6b).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$chapterNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter['title'] ?? 'Bob $chapterNumber',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.photo_library, 
                        color: Color(0xFFff6b6b), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Rasmlar',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
              color: const Color(0xFFff6b6b).withOpacity(0.6), size: 28),
          ],
        ),
      ),
    );
  }
}

// IMAGE READER SCREEN
class ImageReaderScreen extends StatelessWidget {
  final String imagesFolder;
  final String chapterTitle;
  final int chapterNumber;
  final List allChapters;
  final int currentIndex;
  final Map<String, dynamic> manhwa;
  
  const ImageReaderScreen({
    super.key,
    required this.imagesFolder,
    required this.chapterTitle,
    required this.chapterNumber,
    required this.allChapters,
    required this.currentIndex,
    required this.manhwa,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ImageReaderController(imagesFolder: imagesFolder, chapterNumber: chapterNumber),
      tag: 'chapter_$chapterNumber',
    );
    
    final hasNextChapter = currentIndex < allChapters.length - 1;
    
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: controller.toggleControls,
        child: Obx(() => Stack(
          children: [
            if (controller.isLoading.value)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFff6b6b)),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Rasmlar yuklanmoqda...',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
            else if (controller.errorMessage.value.isNotEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, 
                      color: Color(0xFFff6b6b), size: 60),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        controller.errorMessage.value,
                        style: const TextStyle(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => controller._loadImages(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFff6b6b),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Qayta urinish',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (controller.imageUrls.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  children: [
                    ...controller.imageUrls.map((imageUrl) {
                      return CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.fitWidth,
                        width: double.infinity,
                        placeholder: (context, url) => Container(
                          height: 200,
                          color: Colors.black,
                          child: const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFff6b6b)),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          height: 200,
                          color: Colors.black,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.broken_image,
                                  color: Colors.white30, size: 60),
                                const SizedBox(height: 12),
                                Text(
                                  'Rasm yuklanmadi',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        imageBuilder: (context, imageProvider) {
                          return Image(
                            image: imageProvider,
                            fit: BoxFit.fitWidth,
                            width: double.infinity,
                            filterQuality: FilterQuality.high,
                          );
                        },
                      );
                    }).toList(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      color: const Color(0xFF0a0a0a),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1a1a1a),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle,
                                  color: Color(0xFF4ade80), size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  'Bob $chapterNumber tugadi',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (hasNextChapter)
                            ElevatedButton(
                              onPressed: () {
                                final nextChapter = allChapters[currentIndex + 1];
                                final nextChapterNumber = nextChapter['chapter_number'] ?? currentIndex + 2;
                                Get.off(() => ImageReaderScreen(
                                  imagesFolder: nextChapter['images_folder'],
                                  chapterTitle: nextChapter['title'] ?? 'Bob $nextChapterNumber',
                                  chapterNumber: nextChapterNumber,
                                  allChapters: allChapters,
                                  currentIndex: currentIndex + 1,
                                  manhwa: manhwa,
                                ));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFff6b6b),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                minimumSize: const Size(double.infinity, 60),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'Keyingi bob',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Icon(Icons.arrow_forward,
                                    color: Colors.white, size: 24),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1a1a1a),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(0xFFfbbf24).withOpacity(0.3),
                                ),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.auto_stories,
                                    color: Color(0xFFfbbf24), size: 40),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Barcha boblar o\'qildi!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Yangi boblar kutilmoqda...',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: () {
                              Get.back();
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFff6b6b),
                                width: 2,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              minimumSize: const Size(double.infinity, 60),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.list,
                                  color: Color(0xFFff6b6b), size: 24),
                                SizedBox(width: 12),
                                Text(
                                  'Boblar ro\'yxatiga qaytish',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFff6b6b),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              top: controller.showControls.value ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  bottom: 12,
                  left: 8,
                  right: 16,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.9),
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFff6b6b).withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFff6b6b).withOpacity(0.4),
                          ),
                        ),
                        child: const Icon(Icons.arrow_back, 
                          color: Colors.white, size: 20),
                      ),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chapterTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Bob $chapterNumber',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        )),
      ),
    );
  }
}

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

// IMAGE READER CONTROLLER
class ImageReaderController extends GetxController {
  final String imagesFolder;
  final int chapterNumber;
  
  ImageReaderController({required this.imagesFolder, required this.chapterNumber});
  
  final supabase = Supabase.instance.client;
  final imageUrls = <String>[].obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final currentPage = 0.obs;
  final showControls = true.obs;
  late PageController pageController;
  
  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
    _loadImages();
  }
  
  void toggleControls() {
    showControls.value = !showControls.value;
  }
  
  Future<void> _loadImages() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      print('🔍 Loading images from folder: $imagesFolder');
      
      List<FileObject> response;
      String actualPath = '';
      
      final pathVariants = [
        imagesFolder,
        'chapters/$imagesFolder',
        imagesFolder.replaceAll(RegExp(r'^chapters/'), ''),
      ];
      
      bool found = false;
      for (var path in pathVariants) {
        try {
          response = await supabase.storage
              .from('manxva')
              .list(path: path);
          
          print('🔍 Trying path: $path - ${response.length} files');
          
          if (response.isNotEmpty) {
            print('✅ Success with path: $path - ${response.length} files');
            actualPath = path;
            found = true;
            
            final sortedFiles = response
                .where((file) => 
                    file.name.toLowerCase().endsWith('.jpg') || 
                    file.name.toLowerCase().endsWith('.png') ||
                    file.name.toLowerCase().endsWith('.jpeg') ||
                    file.name.toLowerCase().endsWith('.webp'))
                .toList()
              ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
            
            print('🖼️ Image files filtered: ${sortedFiles.length}');
            
            if (sortedFiles.isEmpty) {
              print('⚠️ No image files found in this folder');
              continue;
            }
            
            final urls = <String>[];
            for (var file in sortedFiles) {
              final fullPath = '$actualPath/${file.name}';
              final url = supabase.storage
                  .from('manxva')
                  .getPublicUrl(fullPath);
              
              urls.add(url);
              print('🔗 File: ${file.name}');
              print('   Path: $fullPath');
              print('   URL: $url');
              print('   ---');
            }
            
            if (urls.isNotEmpty) {
              imageUrls.value = urls;
              isLoading.value = false;
              print('✅ Successfully loaded ${urls.length} images');
              return;
            }
          }
        } catch (e) {
          print('❌ Failed path: $path - $e');
        }
      }
      
      if (!found) {
        errorMessage.value = '''
❌ Rasmlar topilmadi!

Database'dagi qiymat: $imagesFolder

Supabase Storage tekshirildi:
• chapters/$imagesFolder ✗
• $imagesFolder ✗

Iltimos tekshiring:
1. Supabase Storage → manxva → chapters/solo-leveling/chapter-001/
2. Papka ichida .jpg yoki .png rasmlar bormi?
3. Bucket "manxva" public'mi?
        ''';
        isLoading.value = false;
        return;
      }
      
    } catch (e) {
      print('❌ Fatal error: $e');
      errorMessage.value = 'Xatolik: $e\n\nFolder: $imagesFolder';
      isLoading.value = false;
    }
  }
  
  void nextPage() {
    if (currentPage.value < imageUrls.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
  
  void previousPage() {
    if (currentPage.value > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }
  
  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

// AUTO SCROLL CONTROLLER
class AutoScrollController extends GetxController {
  late PageController pageController;
  late Timer timer;
  final currentPage = 0.obs;
  final int itemCount;
  
  AutoScrollController({required this.itemCount});
  
  @override
  void onInit() {
    super.onInit();
    pageController = PageController(viewportFraction: 0.85);
    
    timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (currentPage.value < itemCount - 1) {
        currentPage.value++;
      } else {
        currentPage.value = 0;
      }
      
      if (pageController.hasClients) {
        pageController.animateToPage(
          currentPage.value,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }
  
  void onPageChanged(int index) {
    currentPage.value = index;
  }
  
  @override
  void onClose() {
    timer.cancel();
    pageController.dispose();
    super.onClose();
  }
}

// MAIN SCREEN
class ManhwaHomeScreen extends StatelessWidget {
  const ManhwaHomeScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ManhwaController());
    
    return Scaffold(
      backgroundColor: const Color(0xFF0a0a0a),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFff6b6b)),
            ),
          );
        }
        
        if (controller.manhwas.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.book_outlined, 
                  size: 80, color: Colors.white.withOpacity(0.3)),
                const SizedBox(height: 20),
                const Text(
                  'Manhwa topilmadi',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
          );
        }
        
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: const Color(0xFF0a0a0a),
              elevation: 0,
              toolbarHeight: 70,
              flexibleSpace: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      const Text(
                        'MANHWA',
                        style: TextStyle(
                          color: Color(0xFFff6b6b),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          controller.isSearching.value 
                              ? Icons.close_rounded 
                              : Icons.search_rounded,
                          color: const Color(0xFFff6b6b),
                          size: 28,
                        ),
                        onPressed: controller.toggleSearch,
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded, 
                          color: Color(0xFFff6b6b), size: 26),
                        onPressed: controller.fetchManhwas,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // QIDIRUV MAYDONI
            SliverToBoxAdapter(
              child: Obx(() => AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOutCubic,
                height: controller.isSearching.value ? 80 : 0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: controller.isSearching.value ? 1.0 : 0.0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1a1a1a),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFff6b6b).withOpacity(0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFff6b6b).withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: controller.searchController,
                        autofocus: false,
                        onChanged: controller.searchManhwa,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Nomi, muallif yoki janr...',
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 15,
                          ),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.all(14),
                            child: Icon(
                              Icons.search_rounded,
                              color: Color(0xFFff6b6b),
                              size: 26,
                            ),
                          ),
                          suffixIcon: controller.searchQuery.value.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear_rounded,
                                    color: Color(0xFFff6b6b),
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    controller.searchController.clear();
                                    controller.searchManhwa('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )),
            ),
            
            if (!controller.isSearching.value) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          color: const Color(0xFFff6b6b),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Top Manhwalar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.local_fire_department, 
                        color: Color(0xFFff6b6b), size: 22),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 280,
                  child: AutoScrollFeaturedSlider(
                    manhwas: controller.manhwas,
                  ),
                ),
              ),
            ],
            
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, controller.isSearching.value ? 8 : 30, 20, 16),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFFff6b6b),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      controller.searchQuery.value.isNotEmpty 
                          ? 'Natijalar (${controller.filteredManhwas.length})' 
                          : 'Barcha Manhwalar',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            if (controller.filteredManhwas.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 80,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Hech narsa topilmadi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Boshqa so\'z bilan qidiring',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final manhwa = controller.filteredManhwas[index];
                      return ManhwaGridItem(manhwa: manhwa);
                    },
                    childCount: controller.filteredManhwas.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        );
      }),
    );
  }
}

// AUTO SCROLL FEATURED SLIDER
class AutoScrollFeaturedSlider extends StatelessWidget {
  final List<Map<String, dynamic>> manhwas;
  
  const AutoScrollFeaturedSlider({super.key, required this.manhwas});
  
  @override
  Widget build(BuildContext context) {
    final scrollController = Get.put(
      AutoScrollController(itemCount: manhwas.length),
      tag: 'featured_slider',
    );
    
    return PageView.builder(
      controller: scrollController.pageController,
      onPageChanged: scrollController.onPageChanged,
      itemCount: manhwas.length,
      itemBuilder: (context, index) {
        final manhwa = manhwas[index];
        return CompactFeaturedCard(manhwa: manhwa);
      },
    );
  }
}

// COMPACT FEATURED CARD
class CompactFeaturedCard extends StatelessWidget {
  final Map<String, dynamic> manhwa;
  
  const CompactFeaturedCard({super.key, required this.manhwa});
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ManhwaDetailScreen(manhwa: manhwa), 
        transition: Transition.fadeIn),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              manhwa['cover_image'] != null
                  ? CachedNetworkImage(
                      imageUrl: manhwa['cover_image'],
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: const Color(0xFF1a1a1a),
                        child: const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFff6b6b)),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF1a1a1a), Color(0xFF0a0a0a)],
                          ),
                        ),
                      ),
                    )
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1a1a1a), Color(0xFF0a0a0a)],
                        ),
                      ),
                    ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.9),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFfbbf24).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFfbbf24).withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, 
                                  color: Color(0xFFfbbf24), size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  manhwa['rating']?.toString() ?? '9.0',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: manhwa['status'] == 'Ongoing' 
                                  ? const Color(0xFF4ade80) 
                                  : const Color(0xFF60a5fa),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              manhwa['status'] ?? 'Ongoing',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        manhwa['title'] ?? 'Manhwa',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        manhwa['genre'] ?? 'Action',
                        style: const TextStyle(
                          color: Color(0xFFff6b6b),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MANHWA GRID ITEM
class ManhwaGridItem extends StatelessWidget {
  final Map<String, dynamic> manhwa;
  
  const ManhwaGridItem({super.key, required this.manhwa});
  
  @override
  Widget build(BuildContext context) {
    final chapters = manhwa['chapters'] as List? ?? [];
    
    return GestureDetector(
      onTap: () => Get.to(() => ManhwaDetailScreen(manhwa: manhwa),
        transition: Transition.fadeIn),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1a1a1a),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  children: [
                    manhwa['thumbnail_url'] != null
                        ? CachedNetworkImage(
                            imageUrl: manhwa['thumbnail_url'],
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: const Color(0xFF2a2a2a),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFff6b6b)),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: const Color(0xFF2a2a2a),
                              child: const Center(
                                child: Icon(Icons.image_not_supported,
                                  color: Colors.white30, size: 40),
                              ),
                            ),
                          )
                        : Container(
                            color: const Color(0xFF2a2a2a),
                            child: const Center(
                              child: Icon(Icons.image_not_supported,
                                color: Colors.white30, size: 40),
                            ),
                          ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: manhwa['status'] == 'Ongoing'
                              ? const Color(0xFF4ade80)
                              : const Color(0xFF60a5fa),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          manhwa['status'] ?? 'Ongoing',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    manhwa['title'] ?? 'Manhwa',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, 
                        color: Color(0xFFfbbf24), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        manhwa['rating']?.toString() ?? '9.0',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${chapters.length} bob',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CHAPTER SEARCH CONTROLLER
class ChapterSearchController extends GetxController {
  final List chapters;
  final filteredChapters = <Map<String, dynamic>>[].obs;
  final searchQuery = ''.obs;
  final isSearching = false.obs;
  final TextEditingController searchController = TextEditingController();
  
  ChapterSearchController(this.chapters) {
    filteredChapters.value = List<Map<String, dynamic>>.from(chapters);
  }
  
  void searchChapter(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredChapters.value = List<Map<String, dynamic>>.from(chapters);
    } else {
      final chapterNum = int.tryParse(query);
      if (chapterNum != null) {
        filteredChapters.value = chapters.where((chapter) {
          final num = chapter['chapter_number'] ?? 0;
          return num.toString().contains(query);
        }).toList().cast<Map<String, dynamic>>();
      } else {
        filteredChapters.value = chapters.where((chapter) {
          final title = (chapter['title'] ?? '').toString().toLowerCase();
          return title.contains(query.toLowerCase());
        }).toList().cast<Map<String, dynamic>>();
      }
    }
  }
  
  void toggleSearch() {
    isSearching.value = !isSearching.value;
    if (!isSearching.value) {
      clearSearch();
    }
  }
  
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    filteredChapters.value = List<Map<String, dynamic>>.from(chapters);
  }
  
  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}

//