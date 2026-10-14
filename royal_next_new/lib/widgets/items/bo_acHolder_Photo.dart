import 'dart:io';
import 'dart:convert';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/bo_acHolder_NID_Front.dart';
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';
import '../../controller/bo_acHolder_Photo_controller.dart';

class BOAcHolderPhotoPage extends StatefulWidget {
  final String trackingNo;
  const BOAcHolderPhotoPage({Key? key, required this.trackingNo})
      : super(key: key);

  @override
  State<BOAcHolderPhotoPage> createState() => _BOAcHolderPhotoPageState();
}

class _BOAcHolderPhotoPageState extends State<BOAcHolderPhotoPage> {
  late final BOAcHolderPhotoController _controller;
  File? _imageFile1;
  bool isLoading = true;
  String error = '';

  @override
  void initState() {
    super.initState();

    // 🔹 ensure separate controller instance for this page
    if (Get.isRegistered<BOAcHolderPhotoController>(
        tag: "first_${widget.trackingNo}")) {
      Get.delete<BOAcHolderPhotoController>(tag: "first_${widget.trackingNo}");
    }
    _controller =
        Get.put(BOAcHolderPhotoController(), tag: "first_${widget.trackingNo}");
    _controller.setTrackingNo(widget.trackingNo);

    fetchPreview();
  }

  Future<void> fetchPreview() async {
    setState(() {
      isLoading = true;
      error = '';
    });
    try {
      final result =
          await RemoteService.boPreviewAccountHolder(widget.trackingNo);

      if (result != null && result['success'] == true) {
        final fImageBase64 = result['accountsImages']?['fImage'];

        if (fImageBase64 != null && fImageBase64.isNotEmpty) {
          final bytes = base64Decode(fImageBase64);
          final tempDir = Directory.systemTemp;
          final tempFile = File('${tempDir.path}/preview_first_photo.jpg');
          tempFile.writeAsBytesSync(bytes);

          setState(() {
            _imageFile1 = tempFile;
            isLoading = false;
          });

          _controller.setImagePath(tempFile.path);
        } else {
          setState(() {
            isLoading = false;
          });
        }
      } else {
        setState(() {
          error = result?['message'] ?? 'Failed to load data.';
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
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 80,
        preferredCameraDevice: CameraDevice.front,
      );

      if (pickedFile != null) {
        File file = File(pickedFile.path);
        final ext = pickedFile.path.split('.').last.toLowerCase();

        if (source == ImageSource.camera) {
          final bytes = await file.readAsBytes();
          final image = img.decodeImage(bytes);
          if (image != null) {
            final resized = img.copyResize(image, width: 300, height: 300);
            final resizedBytes = (ext == 'png')
                ? img.encodePng(resized)
                : img.encodeJpg(resized, quality: 80);
            final tempPath =
                file.parent.path + '/scaled_${file.uri.pathSegments.last}';
            file = await File(tempPath).writeAsBytes(resizedBytes);
          }
        }

        final fileSize = await file.length();
        if ((ext == 'jpg' || ext == 'jpeg' || ext == 'png') &&
            fileSize <= 300 * 1024) {
          setState(() {
            _imageFile1 = file;
          });
          _controller.setImagePath(file.path);
        } else {
          Get.snackbar(
            'Invalid File',
            'Please select a JPG or PNG image under 300KB.',
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to pick or process image: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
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
        title: const Text('Document Upload (First A/C Photo)',
            style: TextStyle(
                color: Color(0xFF1565C0),
                fontWeight: FontWeight.bold,
                fontSize: 24)),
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
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _imageFile1 == null
                      ? const Center(
                          child: Text(
                            'First A/C\nHolder\nPhoto',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 28),
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(_imageFile1!, fit: BoxFit.cover),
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
                    fontSize: 16),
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
                            horizontal: 32, vertical: 12)),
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
                                horizontal: 32, vertical: 12)),
                        onPressed: _imageFile1 == null ||
                                _controller.isLoading.value
                            ? null
                            : () async {
                                await _controller.uploadPhoto();
                                if (_controller.success.value) {
                                  Get.to(() => BOAcHolderNIDFrontPage(
                                      trackingNo: widget.trackingNo));
                                } else if (_controller
                                    .errorMessage.value.isNotEmpty) {
                                  Get.snackbar(
                                      'Error', _controller.errorMessage.value,
                                      backgroundColor: Colors.red,
                                      colorText: Colors.white);
                                }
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
