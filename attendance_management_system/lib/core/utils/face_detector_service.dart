import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:camera/camera.dart';
class FaceDetectorService {
  late FaceDetector _faceDetector;

  FaceDetectorService() {
    // Initialize with high accuracy performance
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableContours: false,
        enableClassification: false,
      ),
    );
  }

  /// Detect faces from a camera image
  Future<List<Face>> detectFromImage(XFile imageFile) async {
    final InputImage inputImage = InputImage.fromFilePath(imageFile.path);
    return await _faceDetector.processImage(inputImage);
  }

  void dispose() {
    _faceDetector.close();
  }
}
