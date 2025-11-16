import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:loanflow/services/ocr_service.dart';
import 'package:permission_handler/permission_handler.dart';

class OCRCameraScreen extends StatefulWidget {
  final String documentType;

  const OCRCameraScreen({super.key, required this.documentType});

  @override
  State<OCRCameraScreen> createState() => _OCRCameraScreenState();
}

class _OCRCameraScreenState extends State<OCRCameraScreen> {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      try {
        _cameras = await availableCameras();
        if (_cameras.isNotEmpty) {
          _controller = CameraController(
            _cameras[0],
            ResolutionPreset.high,
            enableAudio: false,
          );
          await _controller!.initialize();
          if (mounted) {
            setState(() => _isInitialized = true);
          }
        }
      } catch (e) {
        debugPrint('Error initializing camera: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to initialize camera')),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera permission denied')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _captureAndProcess() async {
    if (_controller == null || !_controller!.value.isInitialized || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final image = await _controller!.takePicture();
      final recognizedText = await OCRService.recognizeTextFromImage(image);
      
      Map<String, String> parsedData;
      if (widget.documentType == 'aadhar') {
        parsedData = OCRService.parseAadharText(recognizedText);
      } else {
        parsedData = OCRService.parsePANText(recognizedText);
      }

      if (mounted) {
        Navigator.pop(context, parsedData);
      }
    } catch (e) {
      debugPrint('Error capturing and processing: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to process image')),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('Scan ${widget.documentType == 'aadhar' ? 'Aadhar' : 'PAN'} Card'),
      ),
      body: _isInitialized
        ? Stack(
            children: [
              Center(child: CameraPreview(_controller!)),
              if (_isProcessing)
                Container(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16),
                        Text(
                          'Processing...',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              Positioned(
                bottom: 32,
                left: 0,
                right: 0,
                child: Center(
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Position the ${widget.documentType == 'aadhar' ? 'Aadhar' : 'PAN'} card within the frame',
                          style: TextStyle(color: Colors.white, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 24),
                      FloatingActionButton.large(
                        onPressed: _isProcessing ? null : _captureAndProcess,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Icon(Icons.camera_alt, size: 36),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )
        : Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
    );
  }
}
