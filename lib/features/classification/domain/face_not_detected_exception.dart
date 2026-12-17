/// Thrown when ML Kit cannot find a face in the photo the user picked.
///
/// The classification pipeline stops here: neither skin model is run on an
/// image that does not contain a face.
class FaceNotDetectedException implements Exception {
  const FaceNotDetectedException();

  @override
  String toString() => 'No face detected in the photo.';
}
