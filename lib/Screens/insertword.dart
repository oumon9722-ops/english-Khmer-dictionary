
import 'package:app/Controller/mydata.dart';
import 'package:app/dbhelper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddWordScreen extends StatefulWidget {
  final Map<String, dynamic>? wordData;

  const AddWordScreen({
    super.key,
    this.wordData,
  });

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final TextEditingController englishword = TextEditingController();
  final TextEditingController englishphonetic = TextEditingController();
  final TextEditingController khmerphonetic = TextEditingController();
  final TextEditingController partofspeech = TextEditingController();
  final TextEditingController khmerdef = TextEditingController();

  static const Color primaryBlue = Color(0xFF1A73E8);

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.wordData != null) {
      englishword.text =
          (widget.wordData!['englishword'] ?? '').toString();

      englishphonetic.text =
          (widget.wordData!['englishphonetic'] ?? '').toString();

      khmerphonetic.text =
          (widget.wordData!['khmerphonetic'] ?? '').toString();

      partofspeech.text =
          (widget.wordData!['partofspeech'] ?? '').toString();

      khmerdef.text =
          (widget.wordData!['khmerdef'] ?? '').toString();
    }
  }

  @override
  void dispose() {
    englishword.dispose();
    englishphonetic.dispose();
    khmerphonetic.dispose();
    partofspeech.dispose();
    khmerdef.dispose();
    super.dispose();
  }

  Future<void> saveWord(MyData myData) async {
    if (isSaving) return;

    if (englishword.text.trim().isEmpty ||
        khmerphonetic.text.trim().isEmpty) {
      Get.snackbar(
        "Required Fields",
        "Please fill in at least the English Word and Khmer Phonetic",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final DBHelper helper = DBHelper();

      await helper.initDB();

      final Map<String, dynamic> row = {
        'englishword': englishword.text.trim(),
        'partofspeech': partofspeech.text.trim(),
        'englishphonetic': englishphonetic.text.trim(),
        'khmerphonetic': khmerphonetic.text.trim(),
        'khmerdef': khmerdef.text.trim(),
      };

      if (widget.wordData != null) {
        // UPDATE EXISTING WORD

        row['id'] = widget.wordData!['id'];

        await helper.updateWord(row);

        final int index = myData.words.indexWhere(
          (word) => word['id'] == row['id'],
        );

        if (index >= 0) {
          myData.words[index] = row;
        }

        Get.snackbar(
          "Success",
          "Word updated successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        // INSERT NEW WORD

        final int newId = await helper.insertWord(
          englishword: row['englishword'],
          englishphonetic: row['englishphonetic'],
          khmerphonetic: row['khmerphonetic'],
          partofspeech: row['partofspeech'],
          khmerdef: row['khmerdef'],
        );

        row['id'] = newId;

        // Add new word to controller list
        myData.words.insert(0, row);

        Get.snackbar(
          "Success",
          "Word added successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      Get.snackbar(
        "Error",
        "Unable to save word: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.wordData != null;
    final MyData myData = Get.find<MyData>();

    return Obx(() {
      final bool isDark = myData.isDarkMode.value;

      return Scaffold(
        backgroundColor:
            isDark ? Colors.grey[900] : Colors.grey[50],

        appBar: AppBar(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          title: Text(
            isEditing ? "Edit Word" : "Add New Word",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 0,
                color: isDark ? Colors.grey[850] : Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(
                    color: isDark
                        ? Colors.grey[700]!
                        : Colors.grey[200]!,
                  ),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    children: [
                      // ENGLISH WORD
                      TextField(
                        controller: englishword,
                        decoration: InputDecoration(
                          labelText: "English Word *",
                          prefixIcon: const Icon(
                            Icons.language,
                            color: primaryBlue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // PART OF SPEECH
                      TextField(
                        controller: partofspeech,
                        decoration: InputDecoration(
                          labelText:
                              "Part of Speech (e.g. n, v, adj)",
                          prefixIcon: const Icon(
                            Icons.category,
                            color: primaryBlue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ENGLISH PHONETIC
                      TextField(
                        controller: englishphonetic,
                        decoration: InputDecoration(
                          labelText:
                              "English Phonetic (IPA, e.g. bʊk)",
                          prefixIcon: const Icon(
                            Icons.record_voice_over,
                            color: primaryBlue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // KHMER PHONETIC
                      TextField(
                        controller: khmerphonetic,
                        decoration: InputDecoration(
                          labelText: "Khmer Phonetic * (e.g. ប៊ុកខ៍)",
                          prefixIcon: const Icon(
                            Icons.translate,
                            color: primaryBlue,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // KHMER DEFINITION
                      TextField(
                        controller: khmerdef,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: "Khmer Definition (Meaning)",
                          hintText:
                              "Enter Khmer definition or explanation",
                          alignLabelWithHint: true,

                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 60),
                            child: Icon(
                              Icons.menu_book,
                              color: primaryBlue,
                            ),
                          ),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // SAVE / UPDATE BUTTON
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                onPressed: isSaving
                    ? null
                    : () => saveWord(myData),

                child: isSaving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        isEditing
                            ? "Update Changes"
                            : "Save Word",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
