import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:typed_data';
import 'uploadClass.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'EditImageScreen.dart';
import 'dart:convert';
import 'loader.dart';

void main() => runApp(MaterialApp(
      home: HomeScreen(user: "User2"),
      debugShowCheckedModeBanner: false,
    ));

class HomeScreen extends StatefulWidget {
  final String user;
  const HomeScreen({required this.user});
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Upload2 upload = Upload2();
  Uint8List? _imageBytes;
  double _brightness = 1.0;
  double _contrast = 1.0;
  bool _isEditing = false;
  int _rotationAngle = 0;

  late Widget _overlay;

  Future<void> _pickImageFromGallery() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _resetFilters();
      });
    }
  }

  Future<void> _pickImageFromCamera() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _resetFilters();
      });
    }
  }

  Future<void> _cropImage() async {
    if (_imageBytes == null) return;

    // Save the Uint8List image as a temporary file
    final tempDir = await getTemporaryDirectory();
    final tempPath = '${tempDir.path}/image.jpg';
    final imageFile = File(tempPath)..writeAsBytesSync(_imageBytes!);

    // Crop the image using ImageCropper
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      aspectRatioPresets: [
        CropAspectRatioPreset.square,
        CropAspectRatioPreset.ratio4x3,
        CropAspectRatioPreset.ratio16x9,
      ],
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
        _imageBytes = bytes;
      });
    }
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

  void _resetFilters() {
    setState(() {
      _brightness = 1.0;
      _contrast = 1.0;
      _rotationAngle = 0;
    });
  }

  void _rotateImage() {
    setState(() {
      _rotationAngle = (_rotationAngle + 90) % 360;
    });
  }

  Future<void> sendImageToModel() async {
    if (_imageBytes != null) {
      setState(() {
        _overlay = ThreeBodyLoaderOverlay();
      });
      final image = await decodeImageFromList(_imageBytes!);
      print(image.width.toString() + " " + image.height.toString());
      final results = await upload.uploadImage(_imageBytes);
      Map<String, dynamic> ham = jsonDecode(results);
      if (ham != null) {
        setState(() {
          _overlay = Text("");
        });
      }
      showAlertDialog3(context, "Do you want to view your results?", ham);
    } else {
      showAlertDialog(context, "please select a photo");
    }
  }

  void showAlertDialog3(BuildContext context, msg, Map<String, dynamic> ham) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Notice"),
          content: Text(msg),
          actions: [
            TextButton(
              child: Text("Archive"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("View"),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed("diagnosis", arguments: ham);
              },
            ),
          ],
        );
      },
    );
  }

  void showAlertDialog(BuildContext context, msg) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("warning"),
          content: Text(msg),
          actions: [
            TextButton(
              child: Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _overlay = Text("");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF673AB7), Color(0xFF9575CD)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.0),
                  bottomRight: Radius.circular(20.0),
                ),
              ),
              padding: EdgeInsets.all(16),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Hey, ',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.normal,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${widget.user}!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Select image to upload',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Stack(children: [
              Column(children: [
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildActionButton(
                      icon: Icons.camera_alt_outlined,
                      label: 'Open Camera',
                      onTap: _pickImageFromCamera,
                    ),
                    SizedBox(width: 90),
                    _buildActionButton(
                      icon: Icons.photo_camera_back_outlined,
                      label: 'Open Gallery',
                      onTap: _pickImageFromGallery,
                    ),
                  ],
                ),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.all(16.0),
                  margin: EdgeInsets.all(10.0),
                  width: double.infinity,
                  height: 400,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 1,
                        offset: Offset(0, 0),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () async {
                      if (_imageBytes != null) {
                        // Navigate to the EditImageScreen and wait for the result
                        final editedImage = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                EditImageScreen(imageBytes: _imageBytes!),
                          ),
                        );

                        // Update the image if editedImage is returned
                        if (editedImage != null && editedImage is Uint8List) {
                          setState(() {
                            _imageBytes = editedImage;
                          });
                        }
                      }
                    },
                    child: Center(
                      child: _imageBytes != null
                          ? ColorFiltered(
                              colorFilter: ColorFilter.matrix(
                                _getColorMatrix(_brightness, _contrast),
                              ),
                              child: Transform.rotate(
                                angle: _rotationAngle * 3.14159 / 180,
                                child: Image.memory(
                                  _imageBytes!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.add_photo_alternate_outlined,
                              color: Colors.deepPurple,
                              size: 50,
                            ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Container(
                  height: 50,
                  width: 150,
                  child: ElevatedButton(
                    onPressed: sendImageToModel,
                    child: Row(
                      children: [
                        Icon(Icons.upload),
                        SizedBox(width: 5),
                        Text(
                          "Upload",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 4,
                      backgroundColor: Color(0xFF9575CD),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
              ]),
              _overlay
            ])
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon),
          iconSize: 40,
          onPressed: onTap,
          color: Colors.deepPurple,
        ),
        Text(label, style: TextStyle(fontSize: 16)),
      ],
    );
  }

  List<double> _getColorMatrix(double brightness, double contrast) {
    double factor = (259 * (contrast + 255)) / (255 * (259 - contrast));
    double b = brightness - 1;

    return [
      factor,
      0,
      0,
      0,
      b,
      0,
      factor,
      0,
      0,
      b,
      0,
      0,
      factor,
      0,
      b,
      0,
      0,
      0,
      1,
      0,
    ];
  }
}
