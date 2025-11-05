import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MaterialApp(
    title: "Library Book Management System",
    home: LibraryScreen(),
  ));
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _copiesController = TextEditingController();
  String _status = "";

  // Firestore collection: books
  final CollectionReference books =
      FirebaseFirestore.instance.collection("books");

  // Function to add a new book
  Future<void> _addBook() async {
    if (_formKey.currentState!.validate()) {
      await books.add({
        'title': _titleController.text,
        'author': _authorController.text,
        'copies': int.parse(_copiesController.text),
      });

      _titleController.clear();
      _authorController.clear();
      _copiesController.clear();

      setState(() {
        _status = "Book added successfully!";
      });
    }
  }

  // Count total books
  int getTotalBooks(List<QueryDocumentSnapshot> records) {
    return records.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Library Book Management System"),
        backgroundColor: Colors.indigo,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: "Enter Book Title",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Please enter book title"
                              : null,
                    ),
                    const SizedBox(height: 10),

                    // Author
                    TextFormField(
                      controller: _authorController,
                      decoration: const InputDecoration(
                        labelText: "Enter Author Name",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Please enter author name"
                              : null,
                    ),
                    const SizedBox(height: 10),

                    // Copies
                    TextFormField(
                      controller: _copiesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Enter Number of Copies",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty
                              ? "Please enter copies available"
                              : null,
                    ),
                    const SizedBox(height: 10),

                    // Button
                    ElevatedButton(
                      onPressed: _addBook,
                      child: const Text("Add Book"),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _status,
                      style: const TextStyle(color: Colors.green),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Firestore stream
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: books.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final records = snapshot.data!.docs;

                  if (records.isEmpty) {
                    return const Center(child: Text("No books found"));
                  }

                  final total = getTotalBooks(records);

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: records.length,
                          itemBuilder: (context, index) {
                            final book = records[index];
                            return ListTile(
                              title: Text(book['title']),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Author: ${book['author']}"),
                                  Text("Copies Available: ${book['copies']}"),
                                  if (book['copies'] == 0)
                                    const Text(
                                      "Not Available – All Copies Issued",
                                      style: TextStyle(color: Colors.red),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "Total Books in Library: $total",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
