import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:image_cropper/image_cropper.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

//void main()=>runApp(MaterialApp(
  //home: EditImageScreen(imageBytes: imageBytes),
//));

class EditImageScreen extends StatefulWidget {
  final Uint8List imageBytes;

  EditImageScreen({required this.imageBytes});

  @override
  _EditImageScreenState createState() => _EditImageScreenState();
}

class _EditImageScreenState extends State<EditImageScreen> {
  double _brightness = 1.0;
  double _contrast = 1.0;
  int _rotationAngle = 0;
  late Uint8List _editedImageBytes;

  @override
  void initState() {
    super.initState();
    _editedImageBytes = widget.imageBytes;
  }

  void _applyBrightness(double value) {
    setState(() {
      _brightness = value;
    });
  }

  void _applyContrast(double value) {
    setState(() {
      _contrast = value;
    });
  }

  Future<void> _cropImage() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempPath = '${tempDir.path}/image.jpg';
      final imageFile = File(tempPath)..writeAsBytesSync(_editedImageBytes);

      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        aspectRatioPresets: [CropAspectRatioPreset.square],
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Colors.deepPurple,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
          IOSUiSettings(
            title: 'Crop Image',
          ),
        ],
      );

      if (croppedFile != null) {
        final bytes = await croppedFile.readAsBytes();
        setState(() {
          _editedImageBytes = bytes;
        });
      }
    } catch (e) {
      print("Error cropping image: $e");
    }
  }

  void _rotateImage() {
    setState(() {
      _rotationAngle = (_rotationAngle + 90) % 360;
    });
  }

  List<double> _getColorMatrix(double brightness, double contrast) {
    double normalizedContrast = contrast;
    double normalizedBrightness = brightness - 1.0;

    return [
      normalizedContrast, 0, 0, 0, normalizedBrightness * 255, // Red
      0, normalizedContrast, 0, 0, normalizedBrightness * 255, // Green
      0, 0, normalizedContrast, 0, normalizedBrightness * 255, // Blue
      0, 0, 0, 1, 0, // Alpha
    ];
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Image",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: _editedImageBytes != null
                  ? ColorFiltered(
                colorFilter: ColorFilter.matrix(
                    _getColorMatrix(_brightness, _contrast)),
                child: Transform.rotate(
                  angle: _rotationAngle * 3.14159 / 180,
                  child: Image.memory(
                    _editedImageBytes,
                    fit: BoxFit.cover,
                    width: MediaQuery.of(context).size.width * 0.9,
                  ),
                ),
              )
                  : const Text("No image to display"),
            ),
            const SizedBox(height: 20),
            const Text("Brightness"),
            Slider(
              value: _brightness,
              min: 0.5,
              max: 1.5,
              onChanged: _applyBrightness,
            ),
            const Text("Contrast"),
            Slider(
              value: _contrast,
              min: 0.5,
              max: 1.5,
              onChanged: _applyContrast,
            ),
            const SizedBox(height: 20,),
            ElevatedButton(
              onPressed: _cropImage,
              child: const Text("Crop Image"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)
                )
              ),
            ),
            SizedBox(height: 20,),
            ElevatedButton(
              onPressed: _rotateImage,
              child: const Text("Rotate Image"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)
                ),
              ),
            ),
            SizedBox(height: 20,),
          ],
        ),
      ),
      // Add the "Confirm" button at the bottom-right corner
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // When the confirm button is pressed, go back to the previous page
          Navigator.pop(context, _editedImageBytes);
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.check, color: Colors.white,),
      ),
    );
  }
}
