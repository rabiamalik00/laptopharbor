import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/product_model.dart';

class AdminAddEditProductScreen extends StatefulWidget {
  const AdminAddEditProductScreen({super.key, this.existing});

  final Product? existing;

  @override
  State<AdminAddEditProductScreen> createState() =>
      _AdminAddEditProductScreenState();
}

class _AdminAddEditProductScreenState extends State<AdminAddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _name;
  late final TextEditingController _brand;
  late final TextEditingController _price;
  late final TextEditingController _description;
  late final TextEditingController _rating;
  late final TextEditingController _reviews;
  late final TextEditingController _specs;
  
  // Category Controller
  final TextEditingController _categoryController = TextEditingController();

  final List<String> _categories = ['Business', 'Gaming', 'General', 'Student', 'Ultrabook'];

  bool _inStock = true;
  bool _featured = false;
  String? _imageUrl;
  bool _isProcessLoading = false; 
  
  final ImagePicker _picker = ImagePicker();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String _cloudName = 'dy976ugjj';
  final String _uploadPreset = 'flutter_upload';

  bool get isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _brand = TextEditingController(text: p?.brand ?? '');
    _categoryController.text = p?.category ?? 'General';
    _price = TextEditingController(text: p != null ? p.price.toString() : '');
    _description = TextEditingController(text: p?.description ?? '');
    _rating = TextEditingController(text: p != null ? p.rating.toString() : '4.5');
    _reviews = TextEditingController(text: p != null ? p.reviewsCount.toString() : '0');

    if (p != null) {
      _inStock = p.inStock;
      _featured = p.isFeatured;
      _imageUrl = p.image;
    }
    _specs = TextEditingController(
      text: p != null
          ? p.specs.entries.map((e) => '${e.key}: ${e.value}').join('\n')
          : 'RAM: 16 GB\nStorage: 512 GB SSD',
    );
  }

  @override
  void dispose() {
    _name.dispose(); _brand.dispose();
    _price.dispose(); _description.dispose(); _rating.dispose();
    _reviews.dispose(); _specs.dispose(); _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(source: source, imageQuality: 70);
      if (file == null) return;

      setState(() => _isProcessLoading = true);
      final bytes = await file.readAsBytes();

      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));

      final response = await http.Response.fromStream(await request.send());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _imageUrl = data['secure_url'];
          _isProcessLoading = false;
        });
      } else {
        setState(() => _isProcessLoading = false);
      }
    } catch (e) {
      setState(() => _isProcessLoading = false);
    }
  }

  Map<String, String> _parseSpecs(String raw) {
    final Map<String, String> result = {};
    for (final line in raw.split('\n')) {
      final parts = line.split(':');
      if (parts.length >= 2) {
        result[parts[0].trim()] = parts.sublist(1).join(':').trim();
      }
    }
    return result;
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrl == null) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please upload an image")));
       return;
    }

    setState(() => _isProcessLoading = true);

    try {
      final id = widget.existing?.id ?? _db.collection('products').doc().id;
      final productData = {
        'id': id,
        'name': _name.text.trim(),
        'brand': _brand.text.trim(),
        'category': _categoryController.text.trim(),
        'price': double.tryParse(_price.text.trim()) ?? 0.0,
        'image': _imageUrl,
        'rating': double.tryParse(_rating.text.trim()) ?? 4.5,
        'reviewsCount': int.tryParse(_reviews.text.trim()) ?? 0,
        'description': _description.text.trim(),
        'specs': _parseSpecs(_specs.text),
        'inStock': _inStock,
        'isFeatured': _featured,
        'createdAt': widget.existing?.createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      };

      await _db.collection('products').doc(id).set(productData, SetOptions(merge: true));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isProcessLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ Title Changed to "Add Product"
      appBar: AppBar(title: Text(isEdit ? 'Edit Product' : 'Add Product')),
      body: _isProcessLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.orange))
        : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GestureDetector(
              onTap: () => _pickAndUploadImage(ImageSource.gallery),
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                  image: _imageUrl != null ? DecorationImage(image: NetworkImage(_imageUrl!), fit: BoxFit.contain) : null,
                  border: Border.all(color: Colors.grey[400]!),
                ),
                child: _imageUrl == null ? const Icon(Icons.add_a_photo, size: 50, color: Colors.grey) : null,
              ),
            ),
            const SizedBox(height: 20),
            
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            
            TextFormField(controller: _brand, decoration: const InputDecoration(labelText: 'Brand', border: OutlineInputBorder())),
            const SizedBox(height: 15),

            // ✅ FIXED AUTOCOMPLETE (No more Assertion Error)
            LayoutBuilder(
              builder: (context, constraints) => RawAutocomplete<String>(
                textEditingController: _categoryController,
                focusNode: FocusNode(), // Fixed: Added internal focus node
                optionsBuilder: (TextEditingValue textEditingValue) {
                  return _categories.where((String option) {
                    return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                  });
                },
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    onFieldSubmitted: (String value) => onFieldSubmitted(),
                    decoration: const InputDecoration(
                      labelText: 'Category (Type new or select)',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    validator: (v) => v!.isEmpty ? 'Category is required' : null,
                  );
                },
                optionsViewBuilder: (context, onSelected, options) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4.0,
                      child: SizedBox(
                        height: 200,
                        width: constraints.maxWidth,
                        child: ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: options.length,
                          itemBuilder: (BuildContext context, int index) {
                            final String option = options.elementAt(index);
                            return ListTile(
                              title: Text(option),
                              onTap: () => onSelected(option),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 15),

            TextFormField(controller: _price, decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()), keyboardType: TextInputType.number),
            const SizedBox(height: 15),

            TextFormField(controller: _specs, maxLines: 3, decoration: const InputDecoration(labelText: 'Specs (Key: Value)', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextFormField(controller: _description, maxLines: 2, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder())),

            SwitchListTile(title: const Text("In Stock"), value: _inStock, onChanged: (v) => setState(() => _inStock = v)),
            SwitchListTile(title: const Text("Featured Product"), value: _featured, onChanged: (v) => setState(() => _featured = v)),
            
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isProcessLoading ? null : _saveProduct,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.black),
                child: Text(isEdit ? "UPDATE PRODUCT" : "UPLOAD PRODUCT", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}