import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadPage extends StatefulWidget {
  final VoidCallback? onSuccess; 

  const UploadPage({super.key, this.onSuccess});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  Uint8List? _imageBytes;
  String? _fileExtension;
  bool _isLoading = false;
  final _supabase = Supabase.instance.client;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();
      final ext = image.name.split('.').last.toLowerCase();

      if (ext == 'jpg' || ext == 'jpeg' || ext == 'png' || ext == 'webp') {
        setState(() {
          _imageBytes = bytes;
          _fileExtension = ext;
        });
      } else {
        _showMessage("Please select a JPG, PNG, or WebP image.");
      }
    }
  }

  Future<void> _uploadImage() async {
    if (_imageBytes == null || _fileExtension == null) {
      _showMessage("No image selected!");
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) {
      _showMessage("You must be logged in to upload.");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final fileName = 'avatars/${user.id}_${DateTime.now().millisecondsSinceEpoch}.${_fileExtension!}';

      
      await _supabase.storage
          .from('images')
          .uploadBinary(
            fileName,
            _imageBytes!,
            fileOptions: FileOptions(contentType: 'image/${_fileExtension!}'),
          );

      
      final imageUrl = _supabase.storage.from('images').getPublicUrl(fileName);

      
      final response = await _supabase
          .from('profiles')
          .update({'avatar_url': imageUrl})
          .eq('id', user.id);

      if (response.error != null) {
        throw Exception(response.error?.message ?? 'Failed to update profile');
      }

      _showMessage("Profile picture updated!");

     
      widget.onSuccess?.call();

      
      setState(() {
        _imageBytes = null;
      });

    } on Exception catch (e) {
      _showMessage("Upload failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        foregroundColor: const Color.fromARGB(255, 205, 233, 237),
        title: Text(
          "Upload Avatar",
          style: GoogleFonts.lobster(fontSize: 26),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          width: 350,
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 117, 31, 67),
                Color.fromARGB(255, 241, 183, 216),
              ],
            ),
            border: Border.all(
              color: const Color.fromARGB(255, 120, 66, 62),
              width: 3,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Card(
            color: const Color.fromARGB(255, 241, 183, 216),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: const BorderSide(
                color: Color.fromARGB(255, 120, 66, 62),
                width: 2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.image,
                    size: 40,
                    color: const Color.fromARGB(255, 149, 83, 123),
                  ),
                  const SizedBox(height: 10),

                  
                  if (_imageBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _imageBytes!,
                        width: 200,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Container(
                      width: 200,
                      height: 150,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 238, 218, 237),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color.fromARGB(255, 120, 66, 62),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.add_a_photo,
                        size: 40,
                        color: Color.fromARGB(255, 149, 83, 123),
                      ),
                    ),
                  const SizedBox(height: 20),

                  Text(
                    _imageBytes != null ? "Image selected" : "No image selected",
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 25),

                  
                  SizedBox(
                    width: double.infinity,
                    height: 35,
                    child: ElevatedButton(
                      onPressed: _pickImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
                        foregroundColor: const Color.fromARGB(255, 205, 233, 237),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                          side: const BorderSide(
                            color: Color.fromARGB(255, 120, 66, 62),
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        "Select Image",
                        style: GoogleFonts.lobster(fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  
                  SizedBox(
                    width: double.infinity,
                    height: 35,
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color.fromARGB(255, 205, 233, 237),
                              ),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: _uploadImage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: const BorderSide(
                                  color: Color.fromARGB(255, 120, 66, 62),
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Text(
                              "Upload Avatar",
                              style: GoogleFonts.lobster(fontSize: 18),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}