import 'dart:convert';
import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:royal_next_app/network/remote_service.dart';
import 'package:royal_next_app/widgets/items/bo_Second_acHolder_NID_Front.dart';
// ...existing code...
import 'package:royal_next_app/widgets/common/royal_touch_drawer.dart';
import '../../controller/bo_acHolder_Photo_controller.dart';

class BOSecondAcHolderPhotoPage extends StatefulWidget {
  final String trackingNo;
  const BOSecondAcHolderPhotoPage({Key? key, required this.trackingNo})
      : super(key: key);

  @override
  State<BOSecondAcHolderPhotoPage> createState() =>
      _BOSecondAcHolderPhotoPageState();
}

class _BOSecondAcHolderPhotoPageState extends State<BOSecondAcHolderPhotoPage> {
  late final BOAcHolderPhotoController _controller;
  File? _imageFile5;
  Map<String, dynamic>? previewData;
  bool isLoading = true;
  String error = '';
  bool agreed = false;

  @override
  void initState() {
    super.initState();

    // 🔹 আলাদা controller instance বানানো হলো tag দিয়ে
    if (Get.isRegistered<BOAcHolderPhotoController>(
        tag: "second_${widget.trackingNo}")) {
      _controller = Get.find<BOAcHolderPhotoController>(
          tag: "second_${widget.trackingNo}");
    } else {
      _controller = Get.put(BOAcHolderPhotoController(),
          tag: "second_${widget.trackingNo}");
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
      final result =
          await RemoteService.boPreviewAccountHolder(widget.trackingNo);
      print(result?['accountsImages']);

      if (result != null && result['success'] == true) {
        final jImageBase64 =
            result['accountsImages']?['jImage']; // 🔹 Second holder photo field
        if (jImageBase64 != null && jImageBase64.isNotEmpty) {
          try {
            final bytes = base64Decode(jImageBase64);
            final tempDir = Directory.systemTemp;
            final tempFile = File('${tempDir.path}/preview_second_photo.jpg');
            tempFile.writeAsBytesSync(bytes);

            setState(() {
              previewData = result;
              _imageFile5 = tempFile;
              isLoading = false;
            });

            _controller.setImagePath(tempFile
                .path); // controller কে জানিয়ে দিলাম যে এই image select হয়েছে
          } catch (e) {
            print('Error decoding second holder photo: $e');
            setState(() {
              previewData = result;
              isLoading = false;
            });
          }
        } else {
          setState(() {
            previewData = result;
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
            _imageFile5 = file;
          });
          _controller.setImagePath(file.path);
        } else {
          Get.snackbar(
              'Invalid File', 'Please select a JPG or PNG image under 300KB.',
              backgroundColor: Colors.red, colorText: Colors.white);
        }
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
        title: const Text('Document Upload (Second A/C Photo)',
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
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: _imageFile5 == null
                      ? const Center(
                          child: Text(
                            'Second A/C\nHolder\nPhoto',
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
                          child: Image.file(_imageFile5!, fit: BoxFit.cover),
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
                        onPressed: _imageFile5 == null ||
                                _controller.isLoading.value
                            ? null
                            : () async {
                                final file = _imageFile5!;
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

                                setState(() {});
                                await _controller
                                    .uploadSecondPhoto(); // 🔹 second holder upload
                                if (_controller.success.value) {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: Colors.white,
                                      title: const Text('Success',
                                          style:
                                              TextStyle(color: Colors.green)),
                                      content: const Text(
                                          'Second A/C Holder Photo uploaded successfully.',
                                          style:
                                              TextStyle(color: Colors.black)),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            Get.to(() =>
                                                BOSecondAcHolderNIDFrontPage(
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
                                setState(() {});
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
