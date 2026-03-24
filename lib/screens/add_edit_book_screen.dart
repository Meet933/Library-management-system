import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/book_model.dart';
import '../providers/book_provider.dart';

class AddEditBookScreen extends StatefulWidget {
  final Book? book;
  const AddEditBookScreen({super.key, this.book});

  @override
  State<AddEditBookScreen> createState() => _AddEditBookScreenState();
}

class _AddEditBookScreenState extends State<AddEditBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final title = TextEditingController();
  final author = TextEditingController();
  final isbn = TextEditingController();
  final quantity = TextEditingController();

  // Updated Premium Palette
  static const Color brandPrimary = Color(0xff4F46E5); // Deeper Indigo
  static const Color brandAccent = Color(0xff06B6D4);  // Cyan Accent
  static const Color bgSurface = Color(0xffF1F5F9);
  static const Color cardWhite = Colors.white;
  static const Color textDark = Color(0xff1E293B);
  static const Color textMuted = Color(0xff64748B);

  @override
  void initState() {
    super.initState();
    if (widget.book != null) {
      title.text = widget.book!.title;
      author.text = widget.book!.author;
      isbn.text = widget.book!.isbn;
      quantity.text = widget.book!.quantity.toString();
    }
  }

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    isbn.dispose();
    quantity.dispose();
    super.dispose();
  }

  String _generateBookId() => '${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(999)}';

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<BookProvider>();

    final book = Book(
      id: widget.book?.id ?? _generateBookId(),
      title: title.text.trim(),
      author: author.text.trim(),
      isbn: isbn.text.trim(),
      quantity: int.parse(quantity.text.trim()),
      isIssued: widget.book?.isIssued ?? false,
    );

    if (widget.book == null) {
      await provider.addBook(book);
    } else {
      await provider.updateBook(widget.book!.id, book);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgSurface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: textDark, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.book == null ? "NEW ENTRY" : "EDIT ENTRY",
          style: const TextStyle(color: textMuted, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              _buildHeader(),
              const SizedBox(height: 32),
              
              // Form Container
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardWhite,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: brandPrimary.withOpacity(0.05),
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _customField(
                      label: "BOOK TITLE",
                      controller: title,
                      hint: "Enter full title",
                      icon: Icons.auto_stories_rounded,
                      validator: (v) => v!.isEmpty ? "Title is required" : null,
                    ),
                    const SizedBox(height: 24),
                    _customField(
                      label: "AUTHOR",
                      controller: author,
                      hint: "Writer's name",
                      icon: Icons.person_rounded,
                      validator: (v) => v!.isEmpty ? "Author is required" : null,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _customField(
                            label: "ISBN-13",
                            controller: isbn,
                            hint: "000-000-000",
                            icon: Icons.qr_code_scanner_rounded,
                            keyboard: TextInputType.number,
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                            validator: (v) => v!.length < 10 ? "Too short" : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: _customField(
                            label: "QTY",
                            controller: quantity,
                            hint: "1",
                            icon: Icons.numbers_rounded,
                            keyboard: TextInputType.number,
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                            validator: (v) => v!.isEmpty ? "!" : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              _buildActionButtons(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [brandPrimary, brandAccent],
          ).createShader(bounds),
          child: Text(
            widget.book == null ? "Archive a Book" : "Update Records",
            style: const TextStyle(
              fontSize: 32, 
              fontWeight: FontWeight.w900, 
              color: Colors.white,
              letterSpacing: -0.5
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Complete the metadata fields below to sync with the central library database.",
          style: TextStyle(color: textMuted, fontSize: 15, height: 1.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _customField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: brandPrimary, letterSpacing: 1.2),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          inputFormatters: formatters,
          validator: validator,
          style: const TextStyle(fontSize: 16, color: textDark, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: textMuted.withOpacity(0.4), fontSize: 15),
            prefixIcon: Icon(icon, size: 20, color: textMuted.withOpacity(0.5)),
            filled: true,
            fillColor: bgSurface.withOpacity(0.5),
            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), 
              borderSide: const BorderSide(color: Colors.transparent)
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), 
              borderSide: const BorderSide(color: brandPrimary, width: 2)
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), 
              borderSide: const BorderSide(color: Colors.redAccent, width: 1)
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20), 
              borderSide: const BorderSide(color: Colors.redAccent, width: 2)
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        GestureDetector(
          onTap: _saveBook,
          child: Container(
            width: double.infinity,
            height: 65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [brandPrimary, brandAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: brandPrimary.withOpacity(0.3), 
                  blurRadius: 20, 
                  offset: const Offset(0, 10)
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.book == null ? "SAVE TO ARCHIVE" : "COMMIT CHANGES",
                style: const TextStyle(
                  fontSize: 15, 
                  fontWeight: FontWeight.w900, 
                  color: Colors.white, 
                  letterSpacing: 1.5
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: textMuted),
          child: const Text(
            "CANCEL AND EXIT", 
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1)
          ),
        ),
      ],
    );
  }
}