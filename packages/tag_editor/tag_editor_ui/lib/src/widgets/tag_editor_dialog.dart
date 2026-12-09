import 'package:flutter/material.dart';
import 'package:tag_editor_hub/tag_editor_hub.dart';
import 'package:tag_editor_protocol/tag_editor_protocol.dart';

class TagEditorDialog extends StatefulWidget {
  final String filePath;
  final AudioTagEntity? initialTag;

  const TagEditorDialog({
    super.key,
    required this.filePath,
    this.initialTag,
  });

  @override
  State<TagEditorDialog> createState() => _TagEditorDialogState();
}

class _TagEditorDialogState extends State<TagEditorDialog> {
  final TagEditorHub _hub = TagEditorHub();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _artistController;
  late TextEditingController _albumController;
  late TextEditingController _yearController;
  late TextEditingController _genreController;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _artistController = TextEditingController();
    _albumController = TextEditingController();
    _yearController = TextEditingController();
    _genreController = TextEditingController();

    if (widget.initialTag != null) {
      _applyTag(widget.initialTag!);
      _isLoading = false;
    } else {
      _loadTags();
    }
  }

  void _applyTag(AudioTagEntity tag) {
    _titleController.text = tag.title;
    _artistController.text = tag.artist;
    _albumController.text = tag.album;
    _yearController.text = tag.year > 0 ? tag.year.toString() : '';
    _genreController.text = tag.genre;
  }

  Future<void> _loadTags() async {
    final tags = await _hub.getTags(widget.filePath);
    if (mounted && tags != null) {
      setState(() {
        _applyTag(tags);
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveTags() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    final updatedTag = AudioTagEntity(
      title: _titleController.text.trim(),
      artist: _artistController.text.trim(),
      album: _albumController.text.trim(),
      year: int.tryParse(_yearController.text.trim()) ?? 0,
      genre: _genreController.text.trim(),
    );

    final success = await _hub.saveTags(widget.filePath, updatedTag);

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
      Navigator.pop(context, success ? updatedTag : null);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _artistController.dispose();
    _albumController.dispose();
    _yearController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit ID3 Audio Tags'),
      content: _isLoading
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (v) => v == null || v.isEmpty ? 'Title cannot be empty' : null,
                    ),
                    TextFormField(
                      controller: _artistController,
                      decoration: const InputDecoration(labelText: 'Artist'),
                    ),
                    TextFormField(
                      controller: _albumController,
                      decoration: const InputDecoration(labelText: 'Album'),
                    ),
                    TextFormField(
                      controller: _genreController,
                      decoration: const InputDecoration(labelText: 'Genre'),
                    ),
                    TextFormField(
                      controller: _yearController,
                      decoration: const InputDecoration(labelText: 'Year'),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
            ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSaving || _isLoading ? null : _saveTags,
          child: _isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }
}
