import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Breaker photos live as JPEG files in the app's own documents folder
/// (`photos/`); a breaker keeps only their file names.
Directory? _dir;

/// Most photos a breaker can have.
const maxPhotos = 6;

/// Finds (and creates) the photos folder. Call once at start.
Future<void> initPhotos() async {
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory('${docs.path}/photos');
  await dir.create(recursive: true);
  _dir = dir;
}

/// The file of a saved photo, or null before [initPhotos] (tests).
File? photoFile(String name) => _dir == null ? null : File('${_dir!.path}/$name');

/// Takes or picks a photo, saved reduced (1600 px, JPEG 80): returns its
/// file name, or null if the user backed out.
Future<String?> addPhoto({required bool camera}) async {
  if (_dir == null) await initPhotos();
  final picked = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 80,
  );
  if (picked == null) return null;
  final name = 'p${DateTime.now().microsecondsSinceEpoch}.jpg';
  await File(picked.path).copy('${_dir!.path}/$name');
  return name;
}

Future<void> deletePhoto(String name) async {
  final f = photoFile(name);
  if (f != null && await f.exists()) await f.delete();
}

/// Deletes photo files no breaker uses any more (a breaker replaced by
/// another one, for example).
Future<void> cleanPhotos(Set<String> keep) async {
  final dir = _dir;
  if (dir == null) return;
  await for (final e in dir.list()) {
    final name = e.uri.pathSegments.last;
    if (e is File && !keep.contains(name)) await e.delete();
  }
}
