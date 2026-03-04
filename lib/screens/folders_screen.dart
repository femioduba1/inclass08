import 'package:flutter/material.dart';
import '../repositories/folder_repository.dart';
import 'cards_screen.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  final FolderRepository _folderRepo = FolderRepository();

  Future<void> _deleteFolder(int folderId, String folderName) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Delete folder?'),
        content: Text(
          'This will delete "$folderName" AND all cards inside it (CASCADE).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _folderRepo.deleteFolder(folderId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted $folderName')),
      );
      setState(() {}); // refresh
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  // ✅ shows a real card image per suit (ace of each suit)
  Widget _suitImage(String suit) {
    String path;
    switch (suit.toLowerCase()) {
      case 'hearts':
        path = 'assets/cards/ace_of_hearts.png';
        break;
      case 'spades':
        path = 'assets/cards/ace_of_spades.png';
        break;
      case 'diamonds':
        path = 'assets/cards/ace_of_diamonds.png';
        break;
      case 'clubs':
        path = 'assets/cards/ace_of_clubs.png';
        break;
      default:
        path = 'assets/cards/ace_of_spades.png';
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        path,
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.image_not_supported, size: 28),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Organizer'),
      ),
      body: FutureBuilder<List<FolderWithCount>>(
        future: _folderRepo.getFoldersWithCounts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final folders = snapshot.data ?? [];

          if (folders.isEmpty) {
            return const Center(child: Text('No folders found.'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            itemCount: folders.length,
            itemBuilder: (context, index) {
              final item = folders[index];
              final folder = item.folder;

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CardsScreen(folder: folder),
                    ),
                  );
                  setState(() {}); // refresh counts after coming back
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _suitImage(folder.folderName),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Delete folder',
                            onPressed: () => _deleteFolder(
                              folder.id!,
                              folder.folderName,
                            ),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        folder.folderName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text('${item.cardCount} cards'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}