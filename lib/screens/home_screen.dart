import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/book_provider.dart';
import '../routes/app_routes.dart';
import 'add_edit_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String filter = "all";

  List<dynamic> _filterBooks(BookProvider provider) {
    final query = _searchController.text.toLowerCase();

    return provider.books.where((book) {
      final matchesSearch = book.title.toLowerCase().contains(query);

      if (filter == "published") return book.isIssued && matchesSearch;
      if (filter == "draft") return !book.isIssued && matchesSearch;

      return matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BookProvider>(context);
    final books = _filterBooks(provider);

    return Scaffold(
      backgroundColor: const Color(0xff05070D),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔥 HEADER GRADIENT
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff5B5FEF),
                    Color(0xff2B2F77),
                  ],
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "My Library",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "${provider.books.length} books",
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            /// 🔍 SEARCH
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search books...",
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon:
                      const Icon(Icons.search, color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xff11131A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            /// 🔘 FILTER CHIPS
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _chip("All", "all", provider.books.length),
                _chip(
                    "Published",
                    "published",
                    provider.books
                        .where((b) => b.isIssued)
                        .length),
                _chip(
                    "Drafts",
                    "draft",
                    provider.books
                        .where((b) => !b.isIssued)
                        .length),
              ],
            ),

            const SizedBox(height: 10),

            /// 📚 LIST
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : books.isEmpty
                      ? const Center(
                          child: Text(
                            "No Books Found",
                            style: TextStyle(color: Colors.white54),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index];

                            return Container(
                              margin:
                                  const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xff11131A),
                                borderRadius:
                                    BorderRadius.circular(18),
                              ),
                              child: Row(
                                children: [
                                  /// LEFT BAR
                                  Container(
                                    width: 4,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Colors.orange,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  /// TEXT
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book.title,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          book.author,
                                          style: const TextStyle(
                                            color: Colors.white54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// MENU
                                  PopupMenuButton(
                                    color: const Color(0xff1A1D26),
                                    icon: const Icon(Icons.more_vert,
                                        color: Colors.white),
                                    onSelected: (value) async {
                                      if (value == "edit") {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AddEditBookScreen(
                                                    book: book),
                                          ),
                                        );
                                      } else if (value ==
                                          "delete") {
                                        provider.deleteBook(
                                            book.id);
                                      } else if (value ==
                                          "toggle") {
                                        await provider
                                            .toggleIssuedStatus(
                                                book.id);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(
                                          value: "toggle",
                                          child:
                                              Text("Toggle Status")),
                                      const PopupMenuItem(
                                          value: "edit",
                                          child: Text("Edit")),
                                      const PopupMenuItem(
                                          value: "delete",
                                          child: Text("Delete")),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),

      /// ➕ FLOATING BUTTON
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xff5B5FEF),
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.addBook);
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Book"),
      ),
    );
  }

  /// 🔘 CHIP
  Widget _chip(String title, String value, int count) {
    final selected = filter == value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: ChoiceChip(
        label: Text("$title ($count)"),
        selected: selected,
        onSelected: (_) {
          setState(() => filter = value);
        },
        selectedColor: const Color(0xff5B5FEF),
        backgroundColor: const Color(0xff1A1D26),
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.white70,
        ),
      ),
    );
  }
}