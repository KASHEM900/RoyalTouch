import 'dart:io';
import 'dart:convert';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/bo_acHolder_Signature.dart';
// ...existing code...
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';
import '../../controller/bo_acHolder_Photo_controller.dart';

class BOAcHolderNIDBackPage extends StatefulWidget {
  final String trackingNo;
  const BOAcHolderNIDBackPage({Key? key, required this.trackingNo})
      : super(key: key);

  @override
  State<BOAcHolderNIDBackPage> createState() => _BOAcHolderPhotoPageState();
}

class _BOAcHolderPhotoPageState extends State<BOAcHolderNIDBackPage> {
  late final BOAcHolderPhotoController _controller;
  File? _imageFile3;
  Map<String, dynamic>? previewData;
  bool isLoading = true;
  String error = '';
  bool agreed = false;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<BOAcHolderPhotoController>()) {
      _controller = Get.find<BOAcHolderPhotoController>();
    } else {
      _controller = Get.put(BOAcHolderPhotoController());
    }
    _controller.setTrackingNo(widget.trackingNo);
    fetchPreview();
  }

  Future<void> fetchPreview() async {
    setState(() {
      isLoading = true;
      error = '';
    });
    try {
      final result3 =
          await RemoteService.boPreviewAccountHolder(widget.trackingNo);
      print(result3?['accountsImages']);
      if (result3 != null && result3['success'] == true) {
        setState(() {
          previewData = result3;
          isLoading = false;
          // Show preview NID back image if available
          final fNIDBackBase64 = result3['accountsImages']?['fNIDBack'];
          if (fNIDBackBase64 != null && fNIDBackBase64.isNotEmpty) {
            try {
              final bytes = base64Decode(fNIDBackBase64);
              final tempDir = Directory.systemTemp;
              final tempFile = File('${tempDir.path}/preview_nid_back.jpg');
              tempFile.writeAsBytesSync(bytes);
              _imageFile3 = tempFile;
              _controller.setImagePath(
                  tempFile.path); // Ensure controller knows image is selected
            } catch (e) {
              print('Error decoding preview NID back image: $e');
            }
          }
        });
      } else {
        setState(() {
          error = result3?['message'] ?? 'Failed to load data.';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      print('Starting NIDBack _pickImage with source: $source');
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80, // compress to ~300KB
        preferredCameraDevice: CameraDevice.front,
      );

      if (pickedFile != null) {
        File file = File(pickedFile.path);
        final ext = pickedFile.path.split('.').last.toLowerCase();

        // Only resize if captured from camera
        if (source == ImageSource.camera) {
          try {
            final bytes = await file.readAsBytes();

            img.Image? image = img.decodeImage(bytes);
            if (image != null) {
              img.Image resized =
                  img.copyResize(image, width: 300, height: 300);
              List<int> resizedBytes;
              if (ext == 'png') {
                resizedBytes = img.encodePng(resized);
              } else {
                resizedBytes = img.encodeJpg(resized, quality: 80);
              }
              // Save resized image to temp file
              final tempPath =
                  file.parent.path + '/scaled_${file.uri.pathSegments.last}';
              file = await File(tempPath).writeAsBytes(resizedBytes);
            } else {
              Get.snackbar('Error', 'Failed to decode image for resizing.',
                  backgroundColor: Colors.red, colorText: Colors.white);
              return;
            }
          } catch (e) {
            Get.snackbar('Error', 'Error during image resizing: $e',
                backgroundColor: Colors.red, colorText: Colors.white);
            return;
          }
        }
        final fileSize = await file.length();

        if ((ext == 'jpg' || ext == 'jpeg' || ext == 'png') &&
            fileSize <= 300 * 1024) {
          setState(() {
            _imageFile3 = file;
          });
          _controller.setImagePath(file.path);
        } else {
          Get.snackbar(
              'Invalid File', 'Please select a JPG or PNG image under 300KB.',
              backgroundColor: Colors.red, colorText: Colors.white);
        }
      } else {
        print('No file picked.');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick or process image: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackingNo = widget.trackingNo;
    return Scaffold(
      drawer: RoyalTouchDrawer(trackingNo: trackingNo),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1565C0)),
        title: const Text('Document Upload (NID Back)',
            style: TextStyle(
                color: Color(0xFF1565C0),
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF1565C0), size: 32),
            onPressed: () => Scaffold.of(context).openDrawer(),
            tooltip: 'BO PROFILE MENU',
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 350,
                  height: 200,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _imageFile3 == null
                      ? const Center(
                          child: Text(
                            'First A/C\nHolder NID-\nBack',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                            ),
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(_imageFile3!, fit: BoxFit.cover),
                        ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 220,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _pickImage(ImageSource.camera),
                  child: const Text('Capture Photo',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 220,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _pickImage(ImageSource.gallery),
                  child: const Text('Browse Photo',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ),
              ),
              const SizedBox(height: 60),
              const Text(
                'Click Photo in well lighted area and in a clear background. Upload scanned copies of the required documents in PNG or JPG format under 300KB',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 12),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22)),
                  ),
                  Obx(() => ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1976D2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                        ),
                        onPressed: _imageFile3 == null ||
                                _controller.isLoading.value
                            ? null
                            : () async {
                                // Validate file again before upload
                                final file = _imageFile3!;
                                final fileSize = await file.length();
                                final ext =
                                    file.path.split('.').last.toLowerCase();
                                if (!(ext == 'jpg' ||
                                    ext == 'jpeg' ||
                                    ext == 'png')) {
                                  Get.snackbar('Invalid File',
                                      'Only JPG or PNG images allowed.',
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white);
                                  return;
                                }
                                if (fileSize > 300 * 1024) {
                                  Get.snackbar('File Too Large',
                                      'Image must be under 300KB.',
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white);
                                  return;
                                }
                                setState(() {}); // trigger loading
                                await _controller.uploadNIDBckPhoto();
                                if (_controller.success.value) {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: Colors.white,
                                      title: const Text('Success',
                                          style:
                                              TextStyle(color: Colors.green)),
                                      content: const Text(
                                          'NID Back Photo uploaded successfully.',
                                          style:
                                              TextStyle(color: Colors.black)),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            Get.to(() =>
                                                BOAcHolderSignaturePage(
                                                    trackingNo:
                                                        widget.trackingNo));
                                          },
                                          child: const Text('OK',
                                              style: TextStyle(
                                                  color: Colors.black)),
                                        ),
                                      ],
                                    ),
                                  );
                                } else if (_controller
                                    .errorMessage.value.isNotEmpty) {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: Colors.white,
                                      title: const Text('Error',
                                          style: TextStyle(color: Colors.red)),
                                      content: Text(
                                          _controller.errorMessage.value,
                                          style: const TextStyle(
                                              color: Colors.black)),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          child: const Text('OK',
                                              style: TextStyle(
                                                  color: Colors.black)),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                setState(() {}); // reset loading indicator
                              },
                        child: _controller.isLoading.value
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Next',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22)),
                      )),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
