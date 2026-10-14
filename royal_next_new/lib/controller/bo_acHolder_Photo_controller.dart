import 'package:get/get.dart';
import 'package:royal_next_app/network/remote_service.dart';

import 'dart:io';

class BOAcHolderPhotoController extends GetxController {
  var isLoading = false.obs;
  var success = false.obs;
  var errorMessage = ''.obs;
  String trackingNo = '';
  String imagePath = '';

  void setTrackingNo(String no) {
    trackingNo = no;
  }

  void setImagePath(String path) {
    imagePath = path;
  }

  // A/C Holder Image

  Future<void> uploadPhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result =
          await RemoteService.uploadAccountHolderPhoto(trackingNo, imagePath);
      print("image result: $trackingNo,$imagePath ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadNIDFrontPhoto({String? previewImagePath}) async {
    // Use previewImagePath if imagePath is empty
    String pathToUse =
        imagePath.isNotEmpty ? imagePath : (previewImagePath ?? '');
    print(
        'uploadNIDFrontPhoto: imagePath=$imagePath, previewImagePath=$previewImagePath, pathToUse=$pathToUse');
    print('trackingNo: $trackingNo');
    if (pathToUse.isEmpty || trackingNo.isEmpty) {
      // Try to find a temp file from preview (both jpg and png)
      final tempDir = Directory.systemTemp;
      final tempJpg = File('${tempDir.path}/preview_nid_front.jpg');
      final tempPng = File('${tempDir.path}/preview_nid_front.png');
      if (tempJpg.existsSync()) {
        pathToUse = tempJpg.path;
        print('Found temp preview image (jpg): $pathToUse');
      } else if (tempPng.existsSync()) {
        pathToUse = tempPng.path;
        print('Found temp preview image (png): $pathToUse');
      }
    }
    if (pathToUse.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result = await RemoteService.uploadAcHolderNIDFRONTPhoto(
          trackingNo, pathToUse);
      print("image result: $trackingNo,$pathToUse ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload NID Front Photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print("image result: ${errorMessage.value}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadNIDBckPhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result =
          await RemoteService.uploadAcHolderNIDBCKPhoto(trackingNo, imagePath);
      print("image result: $trackingNo,$imagePath ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload NID Back Photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print("image result: ${errorMessage.value}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadSignaturePhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result = await RemoteService.uploadAcHolderSingaturePhoto(
          trackingNo, imagePath);
      print("image result: $trackingNo,$imagePath ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload Signature Photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print("image result: ${errorMessage.value}");
    } finally {
      isLoading.value = false;
    }
  }

  // Second A/C Holder Image

  Future<void> uploadSecondPhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result =
          await RemoteService.uploadSecondPhoto(trackingNo, imagePath);
      //print("image result: $trackingNo,$imagePath ");
      print("image result: $result ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadSecondNIDFrontPhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result = await RemoteService.uploadSecondAcHolderNIDFRONTPhoto(
          trackingNo, imagePath);
      print("image result: $trackingNo,$imagePath ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload NID Front Photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print("image result: ${errorMessage.value}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadSecondNIDBckPhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result = await RemoteService.uploadSecondAcHolderNIDBCKPhoto(
          trackingNo, imagePath);
      print("image result: $trackingNo,$imagePath ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload NID Back Photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print("image result: ${errorMessage.value}");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> uploadSecondSignaturePhoto() async {
    if (imagePath.isEmpty || trackingNo.isEmpty) {
      errorMessage.value = 'Please select a photo.';
      success.value = false;
      return;
    }
    isLoading.value = true;
    errorMessage.value = '';
    success.value = false;
    try {
      final result = await RemoteService.uploadSecondAcHolderSingaturePhoto(
          trackingNo, imagePath);
      print("image result: $trackingNo,$imagePath ");
      if (result) {
        success.value = true;
      } else {
        errorMessage.value = 'Failed to upload Signature Photo.';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print("image result: ${errorMessage.value}");
    } finally {
      isLoading.value = false;
    }
  }
}
