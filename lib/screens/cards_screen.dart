import 'package:flutter/material.dart';
import '../models/folder.dart';
import '../models/playing_card.dart';
import '../repositories/card_repository.dart';

class CardsScreen extends StatefulWidget {
  final Folder folder;

  const CardsScreen({super.key, required this.folder});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

class _CardsScreenState extends State<CardsScreen> {
  final CardRepository _cardRepo = CardRepository();

  Future<void> _deleteCard(int cardId) async {
    try {
      await _cardRepo.deleteCard(cardId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Card deleted')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Widget _cardImage(String? path) {
    if (path == null || path.isEmpty) {
      return const Icon(Icons.image_not_supported, size: 40);
    }

    // Asset image
    return Image.asset(
      path,
      width: 50,
      height: 70,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.image_not_supported, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.folder.folderName),
      ),
      body: FutureBuilder<List<PlayingCard>>(
        future: _cardRepo.getCardsByFolder(widget.folder.id!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final cards = snapshot.data ?? [];

          if (cards.isEmpty) {
            return const Center(child: Text('No cards in this folder.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (context, index) {
              final c = cards[index];

              return ListTile(
                leading: _cardImage(c.imageUrl),
                title: Text(c.cardName),
                subtitle: Text(c.suit),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteCard(c.id!),
                ),
              );
            },
          );
        },
      ),
    );
  }
}