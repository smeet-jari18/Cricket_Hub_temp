import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/app_theme.dart';
import '../../core/form_error_text.dart';
import '../../core/label_text.dart';
import '../../models/ground_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/photo_picker.dart';
import '../../services/storage_service.dart';
import '../../services/ground_service.dart';
import '../../l10n/generated/app_localizations.dart';

/// Sprint 9's `owner_create_ground_screen.dart` — the 4-step wizard described
/// in `CricketHub_Implementation_Plan_Phase3.md` ("Ground owner onboarding
/// drop-off" risk -> "4-step wizard with autosave").
///
/// Step 1 Basics · Step 2 Pricing & hours · Step 3 Pitch & amenities ·
/// Step 4 Review & submit.
///
/// On submit it calls the previously-unreachable `GroundService.createGround`
/// and then `submitForVerification`, so the listing lands in
/// `pending_verification` for an admin to approve.
class OwnerCreateGroundScreen extends StatefulWidget {
  const OwnerCreateGroundScreen({super.key});

  static const String route = '/owner-create-ground';

  @override
  State<OwnerCreateGroundScreen> createState() =>
      _OwnerCreateGroundScreenState();
}

class _OwnerCreateGroundScreenState extends State<OwnerCreateGroundScreen> {
  static const int _steps = 4;

  final _formKey = GlobalKey<FormState>();

  int _step = 0;
  bool _busy = false;

  // Step 1
  final _name = TextEditingController();
  final _city = TextEditingController(text: 'Ahmedabad');
  final _address = TextEditingController();

  // Step 2
  final _weekday = TextEditingController(text: '1200');
  final _weekend = TextEditingController(text: '1500');
  final _fullDay = TextEditingController(text: '0');
  TimeOfDay _open = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay _close = const TimeOfDay(hour: 22, minute: 0);
  int _slotMinutes = 120;

  // Step 3
  String _pitchType = 'turf';
  final Set<String> _amenities = {'floodlights'};

  // Step 3 — listing photos (uploaded after the document exists, because the
  // Storage path is grounds/{groundId}/... and the id comes from Firestore).
  final PhotoPicker _picker = PhotoPicker();
  final List<PickedPhoto> _photos = [];

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _address.dispose();
    _weekday.dispose();
    _weekend.dispose();
    _fullDay.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------

  static String _hhmm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  bool get _hoursValid {
    final open = _open.hour * 60 + _open.minute;
    final close = _close.hour * 60 + _close.minute;
    return close > open && (close - open) >= _slotMinutes;
  }

  bool _validateStep() {
    final l10n = AppLocalizations.of(context);
    if (_step == 0) {
      return _formKey.currentState?.validate() ?? false;
    }
    if (_step == 1) {
      if (!_hoursValid) {
        _snack(l10n.owErrHours);
        return false;
      }
      for (final c in [_weekday, _weekend]) {
        if ((int.tryParse(c.text.trim()) ?? 0) <= 0) {
          _snack(l10n.owErrRates);
          return false;
        }
      }
    }
    return true;
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final user = context.read<AuthProvider>().appUser;
    if (user == null) return;

    setState(() => _busy = true);
    final service = context.read<GroundService>();
    final storage = context.read<StorageService>();
    try {
      final ground = Ground(
        id: '', // assigned by Firestore
        name: _name.text.trim(),
        ownerUid: user.uid,
        city: _city.text.trim(),
        address: _address.text.trim(),
        lat: 0,
        lng: 0,
        pitchType: _pitchType,
        amenities: _amenities.toList(),
        photos: const [],
        coverPhotoUrl: '',
        priceWeekdayHourly: int.tryParse(_weekday.text.trim()) ?? 0,
        priceWeekendHourly: int.tryParse(_weekend.text.trim()) ?? 0,
        priceFullDay: int.tryParse(_fullDay.text.trim()) ?? 0,
        openTime: _hhmm(_open),
        closeTime: _hhmm(_close),
        slotDurationMinutes: _slotMinutes,
        status: 'draft',
        verified: false,
        avgRating: 0,
        reviewCount: 0,
        bookingCount: 0,
        groundStats: const {},
      );

      final id = await service.createGround(ground);

      // Photos are optional: a listing without them still works, and the
      // owner can add them later from Edit ground. Their failure must not
      // abort the submission — the ground document already exists, so an
      // exception here would leave it in `draft` and make the owner retry,
      // creating a duplicate listing.
      var photosFailed = false;
      if (_photos.isNotEmpty) {
        try {
          final urls = await storage.uploadGroundPhotos(
            groundId: id,
            photos: [for (final p in _photos) (p.bytes, p.contentType)],
          );
          await service.updateGround(id, {
            'photos': urls,
            'cover_photo_url': urls.first,
          });
        } on Exception {
          photosFailed = true;
        }
      }

      await service.submitForVerification(id);

      if (!mounted) return;
      Navigator.pop(context);
      _snack(photosFailed ? l10n.owSubmittedNoPhotos : l10n.owSubmitted);
    } catch (e) {
      if (!mounted) return;
      _snack(l10n.owCouldNotSave);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.list_your_ground)),
      body: Column(
        children: [
          _StepBar(step: _step, steps: _steps),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [_buildStep()],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: Row(
            children: [
              if (_step > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _step -= 1),
                    child: Text(l10n.back),
                  ),
                ),
              if (_step > 0) const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _busy
                      ? null
                      : () {
                          if (!_validateStep()) return;
                          if (_step == _steps - 1) {
                            _submit();
                          } else {
                            setState(() => _step += 1);
                          }
                        },
                  child: Text(
                    _busy
                        ? l10n.commonSaving
                        : _step == _steps - 1
                            ? l10n.owSubmitForVerification
                            : l10n.commonNext,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addPhotos() async {
    final l10n = AppLocalizations.of(context);
    if (_photos.length >= PhotoRules.maxGroundPhotos) {
      _snack(l10n.owMaxPhotos(PhotoRules.maxGroundPhotos));
      return;
    }
    try {
      final picked = await _picker.pickFromGallery();
      if (picked == null) return;
      final problem = PhotoRules.validate(
        sizeBytes: picked.bytes.length,
        contentType: picked.contentType,
      );
      if (problem != null) {
        _snack(formErrorText(l10n, problem) ?? problem);
        return;
      }
      setState(() => _photos.add(picked));
    } catch (e) {
      if (mounted) _snack(l10n.owGalleryError);
    }
  }

  Widget _buildStep() {
    final l10n = AppLocalizations.of(context);
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StepTitle(l10n.owStepBasics),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.ground_name),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? l10n.frmMin3
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _city,
              decoration: InputDecoration(labelText: l10n.city),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.owCityRequired
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.address,
                alignLabelWithHint: true,
              ),
              validator: (v) => (v == null || v.trim().length < 8)
                  ? l10n.owFullAddress
                  : null,
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StepTitle(l10n.owStepPricing),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weekday,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.weekday_hr,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _weekend,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.weekend_hr,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _fullDay,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.full_day_rate_0_not_offered,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _TimeField(
                    label: l10n.opens,
                    value: _open,
                    onPick: (t) => setState(() => _open = t),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TimeField(
                    label: l10n.closes,
                    value: _close,
                    onPick: (t) => setState(() => _close = t),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.slot_length,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final m in AppConstants.slotDurationPresets)
                  ChoiceChip(
                    label: Text(l10n.minutesShort(m)),
                    selected: _slotMinutes == m,
                    onSelected: (_) => setState(() => _slotMinutes = m),
                  ),
              ],
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StepTitle(l10n.owStepPitch),
            Text(
              l10n.pitch_type,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final p in AppConstants.pitchTypes)
                  ChoiceChip(
                    label: Text(pitchTypeText(l10n, p)),
                    selected: _pitchType == p,
                    onSelected: (_) => setState(() => _pitchType = p),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              l10n.amenities,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final a in AppConstants.standardAmenities)
                  FilterChip(
                    label: Text(amenityText(l10n, a)),
                    selected: _amenities.contains(a),
                    onSelected: (on) => setState(() {
                      if (on) {
                        _amenities.add(a);
                      } else {
                        _amenities.remove(a);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.photos,
              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            _PhotoStrip(
              photos: _photos,
              onAdd: _addPhotos,
              onRemove: (i) => setState(() => _photos.removeAt(i)),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.up_to_5_photos_5mb_each,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StepTitle(l10n.owStepReview),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _ReviewRow(l10n.owName, _name.text.trim()),
                    _ReviewRow(l10n.city, _city.text.trim()),
                    _ReviewRow(l10n.address, _address.text.trim()),
                    _ReviewRow(l10n.owWeekday, l10n.hourlyRate(int.tryParse(_weekday.text.trim()) ?? 0)),
                    _ReviewRow(l10n.owWeekend, l10n.hourlyRate(int.tryParse(_weekend.text.trim()) ?? 0)),
                    _ReviewRow(l10n.owHours, '${_hhmm(_open)} – ${_hhmm(_close)}'),
                    _ReviewRow(l10n.slot_length, l10n.minutesShort(_slotMinutes)),
                    _ReviewRow(l10n.owPitch, pitchTypeText(l10n, _pitchType)),
                    _ReviewRow(
                      l10n.amenities,
                      _amenities.isEmpty
                          ? l10n.owNone
                          : _amenities.map((a) => amenityText(l10n, a)).join(', '),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.groundVerificationHelp,
              style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        );
    }
  }
}

// -----------------------------------------------------------------------------

class _StepBar extends StatelessWidget {
  const _StepBar({required this.step, required this.steps});

  final int step;
  final int steps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          for (var i = 0; i < steps; i++) ...[
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i <= step ? AppTheme.primary : AppTheme.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (i != steps - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.onPick,
  });

  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onPick;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showTimePicker(context: context, initialTime: value);
        if (picked != null) onPick(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(
          '${value.hour.toString().padLeft(2, '0')}:'
          '${value.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


/// Horizontal strip of picked photos with an "add" tile.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({
    required this.photos,
    required this.onAdd,
    required this.onRemove,
  });

  final List<PickedPhoto> photos;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < photos.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      photos[i].bytes,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: InkWell(
                      onTap: () => onRemove(i),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded,
                            size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (photos.length < PhotoRules.maxGroundPhotos)
            InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_a_photo_outlined,
                        color: AppTheme.primary, size: 22),
                    const SizedBox(height: 6),
                    Text(l10n.add_photo, style: const TextStyle(fontSize: 10)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
