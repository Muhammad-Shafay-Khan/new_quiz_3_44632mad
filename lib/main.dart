import 'package:flutter/material.dart';

void main() => runApp(const FlashcardApp());

class FlashcardApp extends StatelessWidget {
  const FlashcardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashcard Quiz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.red),
      home: const FlashcardHome(),
    );
  }
}

class FlashcardHome extends StatefulWidget {
  const FlashcardHome({super.key});

  @override
  State<FlashcardHome> createState() => _FlashcardHomeState();
}

class _FlashcardHomeState extends State<FlashcardHome> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<Map<String, String>> _flashcards = [
    {'q': 'What is Your name?', 'a': 'Khan'},
    {'q': 'SAPID', 'a': '44632'},
    {'q': 'What is your batch', 'a': 'CS(Computer Science)'},
    {'q': 'What do you want', 'a': 'To become good in app developing, and game developing and break the countries reliance on western backed apps'},
  ];

  int learnedCount = 0;

  Future<void> _refreshList() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _flashcards.shuffle();
      learnedCount = 0;
    });
  }

  void _addNewCard() {
    final newCard = {
      'q': 'New Question ${_flashcards.length + 1}',
      'a': 'This is the answer.'
    };
    _flashcards.insert(0, newCard);
    _listKey.currentState?.insertItem(0, duration: const Duration(milliseconds: 400));
  }

  void _removeCard(int index) {
    final removedItem = _flashcards.removeAt(index);
    _listKey.currentState?.removeItem(
      index,
          (context, animation) => _buildCard(removedItem, index, animation),
      duration: const Duration(milliseconds: 400),
    );
    setState(() => learnedCount++);
  }

  Widget _buildCard(Map<String, String> card, int index, Animation<double> animation) {
    bool showAnswer = false;

    return SizeTransition(
      sizeFactor: animation,
      child: StatefulBuilder(
        builder: (context, setInnerState) {
          return Dismissible(
            key: UniqueKey(),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _removeCard(index),
            background: Container(
              color: Colors.brown.shade300,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: const Icon(Icons.check, color: Colors.black, size: 30),
            ),
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              elevation: 6,
              child: ListTile(
                title: Text(
                  showAnswer ? card['a']! : card['q']!,
                  style: TextStyle(
                    fontSize: 18,
                    color: showAnswer ? Colors.green : Colors.black,
                  ),
                ),
                trailing: Icon(
                  showAnswer ? Icons.visibility_off : Icons.visibility,
                  color: Colors.blueAccent,
                ),
                onTap: () => setInnerState(() => showAnswer = !showAnswer),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshList,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              floating: true,
              expandedHeight: 150,
              flexibleSpace: FlexibleSpaceBar(
                title: Text('Progress: $learnedCount of ${_flashcards.length + learnedCount} learned'),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.greenAccent, Colors.lightBlueAccent],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedList(
                key: _listKey,
                initialItemCount: _flashcards.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index, animation) =>
                    _buildCard(_flashcards[index], index, animation),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewCard,
        label: const Text('Add Card'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
