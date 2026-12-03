import 'package:aves/redesign/camera/camera_brands.dart';
import 'package:aves/redesign/camera/camera_history_store.dart';
import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:aves/theme/icons.dart';
import 'package:aves/widgets/common/extensions/build_context.dart';
import 'package:aves/widgets/common/providers/media_query_data_provider.dart';
import 'package:aves/widgets/dialogs/aves_dialog.dart';
import 'package:material_ui/material_ui.dart';

class EditEntryCameraDialog extends StatefulWidget {
  static const routeName = '/dialog/edit_entry_camera';

  final int entryCount;

  const EditEntryCameraDialog({
    super.key,
    required this.entryCount,
  });

  @override
  State<EditEntryCameraDialog> createState() => _EditEntryCameraDialogState();
}

class _EditEntryCameraDialogState extends State<EditEntryCameraDialog> {
  final CameraHistoryStore _historyStore = CameraHistoryStore();
  final _brand = ValueNotifier<String>('Apple');
  final _modelController = TextEditingController();
  final _lensController = TextEditingController(text: '后置三摄');
  final _apertureController = TextEditingController();
  final _shutterController = TextEditingController();
  final _isoController = TextEditingController();
  final _focalController = TextEditingController();

  CameraMetadata? _history;

  @override
  void initState() {
    super.initState();
    _historyStore.load().then((history) {
      if (mounted) setState(() => _history = history);
    });
  }

  @override
  void dispose() {
    _brand.dispose();
    _modelController.dispose();
    _lensController.dispose();
    _apertureController.dispose();
    _shutterController.dispose();
    _isoController.dispose();
    _focalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQueryDataProvider(
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return AvesDialog(
            title: l10n.entryInfoActionEditCamera,
            scrollableContent: [
              Text(
                l10n.itemCount(widget.entryCount),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              _buildHistory(context),
              Text(l10n.cameraBrandLabel, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 6),
              ValueListenableBuilder<String>(
                valueListenable: _brand,
                builder: (context, brand, child) {
                  return Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: cameraBrands.map((value) {
                      return ChoiceChip(
                        label: Text(value),
                        selected: brand == value,
                        onSelected: (_) => _brand.value = value,
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildField(_modelController, l10n.cameraModelLabel),
              const SizedBox(height: 12),
              _buildField(_lensController, l10n.cameraLensLabel),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildField(_apertureController, l10n.cameraApertureLabel)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_shutterController, l10n.cameraShutterLabel)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildField(_isoController, l10n.cameraIsoLabel)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildField(_focalController, l10n.cameraFocalLabel)),
                ],
              ),
              const SizedBox(height: 12),
            ],
            actions: [
              const CancelButton(),
              TextButton(
                onPressed: () => _submit(context),
                child: Text(l10n.applyButtonLabel),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHistory(BuildContext context) {
    final history = _history;
    if (history == null) return const SizedBox(height: 8);

    final l10n = context.l10n;
    final name = '${history.brand} ${history.model}'.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(AIcons.cameraAlbum),
          title: Text(name),
          subtitle: Text(history.summary.isEmpty ? l10n.cameraHistoryTitle : history.summary),
          trailing: Text(l10n.cameraHistoryApply),
          onTap: () => _applyHistory(history),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  void _applyHistory(CameraMetadata history) {
    _brand.value = history.brand;
    _modelController.text = history.model;
    _lensController.text = history.lens;
    _apertureController.text = history.aperture;
    _shutterController.text = history.shutter;
    _isoController.text = history.iso;
    _focalController.text = history.focal;
  }

  Future<void> _submit(BuildContext context) async {
    final metadata = CameraMetadata(
      brand: _brand.value,
      model: _modelController.text.trim(),
      lens: _lensController.text.trim(),
      aperture: _apertureController.text.trim(),
      shutter: _shutterController.text.trim(),
      iso: _isoController.text.trim(),
      focal: _focalController.text.trim(),
      writeXmp: true,
      savedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _historyStore.save(metadata);
    if (!context.mounted) return;
    Navigator.maybeOf(context)?.pop<CameraMetadata>(metadata);
  }
}
