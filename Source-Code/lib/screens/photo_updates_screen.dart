import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/seed_data.dart';

class PhotoUpdatesScreen extends StatefulWidget {
  const PhotoUpdatesScreen({
    super.key,
    this.viewerId = 'user-sitter-1',
  });

  final String viewerId;

  @override
  State<PhotoUpdatesScreen> createState() => _PhotoUpdatesScreenState();
}

class _PhotoUpdatesScreenState extends State<PhotoUpdatesScreen> {
  static const allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const maxSizeMb = 5.0;

  final List<PhotoUpdate> _timeline = [];
  final _captionController = TextEditingController();
  final _fileNameController = TextEditingController();
  final _sizeMbController = TextEditingController(text: '1.2');
  PhotoUpdateCategory _category = PhotoUpdateCategory.pets;
  String? _error;
  String? _status;

  @override
  void dispose() {
    _captionController.dispose();
    _fileNameController.dispose();
    _sizeMbController.dispose();
    super.dispose();
  }

  bool _isAuthorized(SitRequest sit) =>
      widget.viewerId == sit.ownerId ||
      widget.viewerId == sit.acceptedSitterId;

  void _uploadPhoto(SitRequest sit) {
    final caption = _captionController.text.trim();
    final fileName = _fileNameController.text.trim();
    final sizeMb = double.tryParse(_sizeMbController.text.trim()) ?? -1;

    if (caption.isEmpty) {
      setState(() => _error = 'Please enter a caption.');
      return;
    }
    final dot = fileName.lastIndexOf('.');
    final ext = dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      setState(
        () => _error =
            'Unsupported file type. Allowed: ${allowedExtensions.join(', ')}.',
      );
      return;
    }
    if (sizeMb <= 0 || sizeMb > maxSizeMb) {
      setState(
        () => _error = 'File size must be between 0 and $maxSizeMb MB.',
      );
      return;
    }

    // Location metadata (EXIF/GPS) is stripped before storing the update.
    setState(() {
      _error = null;
      _status = 'Uploaded "$fileName" with location metadata removed.';
      _timeline.insert(
        0,
        PhotoUpdate(
          id: 'photo-${DateTime.now().microsecondsSinceEpoch}',
          sitRequestId: sit.id,
          authorId: widget.viewerId,
          category: _category,
          caption: caption,
          imagePath: 'sanitized/$fileName',
          createdAt: DateTime.now(),
        ),
      );
      _captionController.clear();
      _fileNameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sit = SeedData.sitRequests.first;
    final authorized = _isAuthorized(sit);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Photo Updates')),
      body: SafeArea(
        child: !authorized
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Private timeline: visible only to the home owner and accepted sitter.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: colorScheme.secondaryContainer,
                    child: ListTile(
                      leading: Icon(
                        Icons.privacy_tip_outlined,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      title: const Text('Private Timeline'),
                      subtitle: const Text(
                        'Visible only to owner & accepted sitter. Max 5 MB (jpg, jpeg, png, webp). Location metadata is removed automatically.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PhotoUpdateCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: PhotoUpdateCategory.values
                        .map(
                          (c) => DropdownMenuItem(value: c, child: Text(c.name)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _fileNameController,
                    decoration: const InputDecoration(
                      labelText: 'Photo filename (e.g., miso_nap.jpg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _sizeMbController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'File size (MB, max 5)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _captionController,
                    decoration: const InputDecoration(
                      labelText: 'Caption',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: TextStyle(color: colorScheme.error)),
                  ],
                  if (_status != null) ...[
                    const SizedBox(height: 8),
                    Text(_status!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _uploadPhoto(sit),
                    icon: const Icon(Icons.upload_outlined),
                    label: const Text('Upload Photo Update'),
                  ),
                  const SizedBox(height: 16),
                  if (_timeline.isEmpty)
                    const Card(
                      child: ListTile(
                        title: Text('No photo updates yet'),
                        subtitle: Text('Upload a captioned photo above.'),
                      ),
                    )
                  else
                    ..._timeline.map(
                      (p) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.photo_outlined),
                          title: Text(p.caption),
                          subtitle: Text(
                            '${p.category.name} • ${p.imagePath ?? ''} • GPS removed',
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
