import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../service/groq_service.dart';
import '../visual_explainer/visual_explainer_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final ImagePicker _picker = ImagePicker();

  final List<File> _selectedImages = [];

  bool _isAnalyzing = false;
  bool _isProcessingImage = false;

  // ============================================================
  // CROP IMAGE
  // ============================================================

  Future<File?> _cropImage(File imageFile) async {
    try {
      if (!await imageFile.exists()) {
        _showError('Selected image could not be found.');
        return null;
      }

      final CroppedFile? croppedFile =
          await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Study Note',
            toolbarColor: const Color(0xFF102A43),
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor:
                const Color(0xFF2196F3),
            initAspectRatio:
                CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
        ],
      );

      if (croppedFile == null) {
        return null;
      }

      final File result = File(croppedFile.path);

      if (!await result.exists()) {
        _showError('Cropped image could not be created.');
        return null;
      }

      return result;
    } catch (e) {
      _showError('Image cropping failed:\n$e');
      return null;
    }
  }

  // ============================================================
  // TAKE PHOTO
  // ============================================================

  Future<void> _takePhoto() async {
    if (_isAnalyzing || _isProcessingImage) {
      return;
    }

    try {
      setState(() {
        _isProcessingImage = true;
      });

      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
      );

      if (photo == null) {
        if (mounted) {
          setState(() {
            _isProcessingImage = false;
          });
        }
        return;
      }

      final File originalFile = File(photo.path);

      final File? croppedImage =
          await _cropImage(originalFile);

      if (!mounted) {
        return;
      }

      if (croppedImage != null) {
        setState(() {
          _selectedImages.add(croppedImage);
        });
      }

      setState(() {
        _isProcessingImage = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isProcessingImage = false;
      });

      _showError(
        'Camera error:\n$e',
      );
    }
  }

  // ============================================================
  // SELECT MULTIPLE PHOTOS
  // ============================================================

  Future<void> _pickMultiplePhotos() async {
    if (_isAnalyzing || _isProcessingImage) {
      return;
    }

    try {
      setState(() {
        _isProcessingImage = true;
      });

      final List<XFile> photos =
          await _picker.pickMultiImage(
        imageQuality: 90,
      );

      if (photos.isEmpty) {
        if (mounted) {
          setState(() {
            _isProcessingImage = false;
          });
        }
        return;
      }

      // Crop EVERY selected image individually.
      for (int i = 0; i < photos.length; i++) {
        if (!mounted) {
          return;
        }

        final File originalFile =
            File(photos[i].path);

        final File? croppedImage =
            await _cropImage(originalFile);

        if (!mounted) {
          return;
        }

        if (croppedImage != null) {
          setState(() {
            _selectedImages.add(croppedImage);
          });
        }
      }

      if (mounted) {
        setState(() {
          _isProcessingImage = false;
        });
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isProcessingImage = false;
      });

      _showError(
        'Gallery error:\n$e',
      );
    }
  }

  // ============================================================
  // ANALYZE IMAGES WITH GROQ
  // ============================================================

  Future<void> _analyzePhotos() async {
    if (_selectedImages.isEmpty) {
      _showError(
        'Please take or select at least one photo.',
      );
      return;
    }

    if (_isAnalyzing || _isProcessingImage) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
    });

    try {
      // THIS IS THE GROQ CALL
      final String concept =
          await GroqService.analyzeImages(
        _selectedImages,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isAnalyzing = false;
      });

      final String result = concept.trim();

      if (result.isEmpty) {
        _showError(
          'Groq returned an empty response.',
        );
        return;
      }

      // Show API/network errors directly.
      if (_isGroqError(result)) {
        _showError(result);
        return;
      }

      // Open Visual Explainer.
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              VisualExplainerScreen(
            initialConcept: result,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isAnalyzing = false;
      });

      _showError(
        'Analysis failed:\n$e',
      );
    }
  }

  // ============================================================
  // CHECK GROQ ERROR
  // ============================================================

  bool _isGroqError(String text) {
    final String lower =
        text.toLowerCase();

    return lower.startsWith('groq error') ||
        lower.startsWith('network error') ||
        lower.startsWith('http error') ||
        lower.startsWith('unexpected groq error') ||
        lower.startsWith('image analysis error') ||
        lower.startsWith('connection error') ||
        lower.startsWith('api error');
  }

  // ============================================================
  // REMOVE IMAGE
  // ============================================================

  void _removeImage(int index) {
    if (_isAnalyzing) {
      return;
    }

    if (index < 0 ||
        index >= _selectedImages.length) {
      return;
    }

    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  // ============================================================
  // CLEAR ALL
  // ============================================================

  void _clearAllImages() {
    if (_isAnalyzing) {
      return;
    }

    setState(() {
      _selectedImages.clear();
    });
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            maxLines: 8,
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: Colors.red.shade700,
          duration:
              const Duration(seconds: 6),
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFF071A2B),

      appBar: AppBar(
        title: const Text(
          'AI Notes Scanner',
        ),
        backgroundColor:
            const Color(0xFF102A43),
        foregroundColor:
            Colors.white,
        actions: [
          if (_selectedImages.isNotEmpty)
            IconButton(
              tooltip: 'Clear all',
              onPressed:
                  _isAnalyzing ||
                          _isProcessingImage
                      ? null
                      : _clearAllImages,
              icon: const Icon(
                Icons.delete_sweep,
              ),
            ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(
              height: 18,
            ),

            const Icon(
              Icons.document_scanner,
              size: 62,
              color:
                  Colors.lightBlueAccent,
            ),

            const SizedBox(
              height: 10,
            ),

            const Text(
              'Scan Any Engineering Concept',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 7,
            ),

            const Padding(
              padding:
                  EdgeInsets.symmetric(
                horizontal: 25,
              ),
              child: Text(
                'Take photos or select multiple pages. '
                'Crop every page individually, then let '
                'AI analyze the notes and create an '
                'animated lesson.',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  color:
                      Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),

            const SizedBox(
              height: 18,
            ),

            // ==================================================
            // CAMERA + GALLERY BUTTONS
            // ==================================================

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child:
                        ElevatedButton.icon(
                      onPressed:
                          _isAnalyzing ||
                                  _isProcessingImage
                              ? null
                              : _takePhoto,
                      icon:
                          _isProcessingImage
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth:
                                        2,
                                    color:
                                        Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                ),
                      label: Text(
                        _isProcessingImage
                            ? 'Processing...'
                            : 'Take Photo',
                      ),
                      style:
                          ElevatedButton.styleFrom(
                        minimumSize:
                            const Size(
                          0,
                          52,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child:
                        OutlinedButton.icon(
                      onPressed:
                          _isAnalyzing ||
                                  _isProcessingImage
                              ? null
                              : _pickMultiplePhotos,
                      icon:
                          const Icon(
                        Icons.photo_library,
                      ),
                      label:
                          const Text(
                        'Select Photos',
                      ),
                      style:
                          OutlinedButton.styleFrom(
                        foregroundColor:
                            Colors.white,
                        side:
                            const BorderSide(
                          color:
                              Colors.lightBlue,
                        ),
                        minimumSize:
                            const Size(
                          0,
                          52,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            // ==================================================
            // IMAGE AREA
            // ==================================================

            Expanded(
              child:
                  _selectedImages.isEmpty
                      ? _buildEmptyView()
                      : _buildPhotoGrid(),
            ),

            // ==================================================
            // ANALYZE BUTTON
            // ==================================================

            Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              child: SizedBox(
                width:
                    double.infinity,
                height: 56,
                child:
                    ElevatedButton.icon(
                  onPressed:
                      _isAnalyzing ||
                              _isProcessingImage
                          ? null
                          : _analyzePhotos,

                  icon:
                      _isAnalyzing
                          ? const SizedBox(
                              width: 23,
                              height: 23,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2.5,
                                color:
                                    Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.auto_awesome,
                            ),

                  label: Text(
                    _isAnalyzing
                        ? 'Analyzing with Groq...'
                        : 'Analyze & Create Lesson',
                  ),

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(
                      0xFF1976D2,
                    ),
                    foregroundColor:
                        Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY VIEW
  // ============================================================

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_a_photo_outlined,
            size: 80,
            color:
                Colors.white.withValues(
              alpha: 0.35,
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          const Text(
            'No photos selected',
            style: TextStyle(
              color:
                  Colors.white70,
              fontSize: 17,
            ),
          ),

          const SizedBox(
            height: 5,
          ),

          const Text(
            'You can add multiple pages',
            style: TextStyle(
              color:
                  Colors.white38,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PHOTO GRID
  // ============================================================

  Widget _buildPhotoGrid() {
    return GridView.builder(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 16,
      ),

      itemCount:
          _selectedImages.length,

      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),

      itemBuilder:
          (context, index) {
        final File image =
            _selectedImages[index];

        return Stack(
          children: [
            // IMAGE
            Positioned.fill(
              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(
                  16,
                ),
                child: Image.file(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (
                    context,
                    error,
                    stackTrace,
                  ) {
                    return Container(
                      color:
                          Colors.black26,
                      child:
                          const Center(
                        child: Icon(
                          Icons
                              .broken_image,
                          color:
                              Colors.white54,
                          size: 45,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // PAGE NUMBER
            Positioned(
              top: 7,
              left: 7,
              child: Container(
                padding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration:
                    BoxDecoration(
                  color:
                      Colors.black87,
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),
                child: Text(
                  'Page ${index + 1}',
                  style:
                      const TextStyle(
                    color:
                        Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            // REMOVE BUTTON
            Positioned(
              top: 5,
              right: 5,
              child: Material(
                color:
                    Colors.transparent,
                child: InkWell(
                  onTap:
                      _isAnalyzing ||
                              _isProcessingImage
                          ? null
                          : () {
                              _removeImage(
                                index,
                              );
                            },
                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets
                            .all(
                      5,
                    ),
                    decoration:
                        const BoxDecoration(
                      color:
                          Colors.red,
                      shape:
                          BoxShape.circle,
                    ),
                    child:
                        const Icon(
                      Icons.close,
                      color:
                          Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _selectedImages.clear();
    super.dispose();
  }
}