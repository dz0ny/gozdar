import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';

import '../models/log_entry.dart';
import '../services/location_settings.dart';
import '../services/species_service.dart';
import '../utils/decimal_input.dart';
import '../utils/formats.dart';

class LogEntryForm extends StatefulWidget {
  final LogEntry? logEntry;
  final void Function(LogEntry)? onSave;

  const LogEntryForm({super.key, this.logEntry, this.onSave});

  @override
  State<LogEntryForm> createState() => _LogEntryFormState();
}

class _LogEntryFormState extends State<LogEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _diameterController = TextEditingController();
  final _lengthController = TextEditingController();
  final _volumeController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isCalculateMode = true;
  double? _latitude;
  double? _longitude;
  bool _isLoadingLocation = false;
  double? _calculatedVolume;

  final _speciesService = SpeciesService();
  List<String> _availableSpecies = [];
  String? _selectedSpecies;

  @override
  void initState() {
    super.initState();
    _loadSpecies();
    if (widget.logEntry != null) {
      _initializeFromEntry(widget.logEntry!);
    }
    _diameterController.addListener(_updateCalculatedVolume);
    _lengthController.addListener(_updateCalculatedVolume);
  }

  Future<void> _loadSpecies() async {
    final species = await _speciesService.getSpecies();
    if (!mounted) return;
    setState(() {
      _availableSpecies = species;
    });
  }

  void _initializeFromEntry(LogEntry entry) {
    final isNew = entry.id == 0;
    if (entry.diameter != null && entry.length != null) {
      _isCalculateMode = true;
      _diameterController.text = entry.diameter!.toStringAsFixed(1);
      _lengthController.text = entry.length!.toStringAsFixed(2);
    } else {
      _isCalculateMode = false;
      // Leave the volume field empty for a fresh prefilled entry with no volume.
      if (!(isNew && entry.volume == 0)) {
        _volumeController.text = entry.volume.toStringAsFixed(3);
      }
    }
    _notesController.text = entry.notes ?? '';
    _selectedSpecies = entry.species;
    _latitude = entry.latitude;
    _longitude = entry.longitude;
    _calculatedVolume = isNew && entry.volume == 0 ? null : entry.volume;
  }

  double? _fieldValue(String text, double? original, int decimals) {
    if (original != null && text == original.toStringAsFixed(decimals)) {
      return original;
    }
    return parseDecimal(text);
  }

  double? get _diameter =>
      _fieldValue(_diameterController.text, widget.logEntry?.diameter, 1);
  double? get _length =>
      _fieldValue(_lengthController.text, widget.logEntry?.length, 2);

  void _updateCalculatedVolume() {
    final diameter = _diameter;
    final length = _length;

    if (diameter != null && length != null && diameter > 0 && length > 0) {
      setState(() {
        final entry = widget.logEntry;
        _calculatedVolume =
            entry != null &&
                diameter == entry.diameter &&
                length == entry.length
            ? entry.volume
            : LogEntry.calculateVolume(diameter, length);
      });
    } else {
      setState(() {
        _calculatedVolume = null;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.logsFormLocationServicesDisabled),
            ),
          );
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.logsFormPermissionsDenied)),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.l10n.logsFormPermissionsDeniedForever),
            ),
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: GozdarLocationSettings.currentPosition,
      );
      if (!mounted) return;
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.logsFormLocationAdded)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.logsFormLocationError('$e'))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  void _removeLocation() {
    setState(() {
      _latitude = null;
      _longitude = null;
    });
  }

  Future<void> _showAddSpeciesDialog() async {
    final controller = TextEditingController();
    final newSpecies = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.logsSpeciesAddTitle),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: context.l10n.logsSpeciesNameLabel,
              hintText: context.l10n.logsSpeciesNameHint,
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  Navigator.pop(context, controller.text.trim());
                }
              },
              child: Text(context.l10n.commonAdd),
            ),
          ],
        );
      },
    );

    if (newSpecies != null && newSpecies.isNotEmpty) {
      final added = await _speciesService.addSpecies(newSpecies);
      await _loadSpecies();
      if (!mounted) return;
      // Select the stored spelling when it already existed ("bukev" -> "Bukev").
      final lower = newSpecies.toLowerCase();
      final match = _availableSpecies.firstWhere(
        (s) => s.toLowerCase() == lower,
        orElse: () => newSpecies,
      );
      setState(() {
        _selectedSpecies = match;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added
                ? context.l10n.logsSpeciesAdded(newSpecies)
                : context.l10n.logsSpeciesExists(match),
          ),
        ),
      );
    }
  }

  void _saveEntry() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    double volume;
    double? diameter;
    double? length;

    if (_isCalculateMode) {
      if (_calculatedVolume == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.logsFormInvalidDimensions)),
        );
        return;
      }
      diameter = _diameter;
      length = _length;
      volume = _calculatedVolume!;
    } else {
      volume = _fieldValue(_volumeController.text, widget.logEntry?.volume, 3)!;
    }

    final entry = LogEntry(
      id: widget.logEntry?.id ?? 0,
      diameter: diameter,
      length: length,
      volume: volume,
      latitude: _latitude,
      longitude: _longitude,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
      species: _selectedSpecies,
      createdAt: widget.logEntry?.createdAt,
      // Keep the links of an edited log, or it would drop out of its saved
      // batch / parcel (updateLog replaces the whole row).
      batchId: widget.logEntry?.batchId,
      parcelId: widget.logEntry?.parcelId,
    );

    widget.onSave?.call(entry);
    context.pop();
  }

  @override
  void dispose() {
    _diameterController.dispose();
    _lengthController.dispose();
    _volumeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// A prefilled entry with id == 0 (e.g. passed from the map tab) is still a
  /// new entry, not an edit.
  bool get _isNew => widget.logEntry == null || widget.logEntry!.id == 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isNew ? context.l10n.logsFormTitleNew : context.l10n.commonEdit,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _saveEntry),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            context.l10n.logsFormVolumeModeTitle,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Switch(
                          value: _isCalculateMode,
                          onChanged: (value) {
                            setState(() {
                              _isCalculateMode = value;
                              _calculatedVolume = null;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isCalculateMode
                          ? context.l10n.logsFormModeCalculate
                          : context.l10n.logsFormModeDirect,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: Colors.grey[400]),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isCalculateMode) ...[
              TextFormField(
                controller: _diameterController,
                decoration: InputDecoration(
                  labelText: context.l10n.logsDiameterLabel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.straighten),
                  helperText: context.l10n.logsFormDiameterHelper,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalTextInputFormatter()],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.logsFormDiameterRequired;
                  }
                  final diameter = parseDecimal(value);
                  if (diameter == null || diameter <= 0) {
                    return context.l10n.logsFormDiameterInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lengthController,
                decoration: InputDecoration(
                  labelText: context.l10n.logsLengthLabel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.height),
                  helperText: context.l10n.logsFormLengthHelper,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalTextInputFormatter()],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.logsFormLengthRequired;
                  }
                  final length = parseDecimal(value);
                  if (length == null || length <= 0) {
                    return context.l10n.logsFormLengthInvalid;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_calculatedVolume != null)
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calculate,
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.logsFormCalculatedVolume,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondaryContainer,
                                    ),
                              ),
                              Text(
                                Fmt.m3(_calculatedVolume!),
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSecondaryContainer,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ] else ...[
              TextFormField(
                controller: _volumeController,
                decoration: InputDecoration(
                  labelText: context.l10n.logsFormVolumeLabel,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory),
                  helperText: context.l10n.logsFormVolumeHelper,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [DecimalTextInputFormatter()],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return context.l10n.logsFormVolumeRequired;
                  }
                  final volume = parseDecimal(value);
                  if (volume == null || volume <= 0) {
                    return context.l10n.logsFormVolumeInvalid;
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    // Only use selected species if it exists in available species
                    initialValue:
                        _selectedSpecies != null &&
                            _availableSpecies.contains(_selectedSpecies)
                        ? _selectedSpecies
                        : null,
                    decoration: InputDecoration(
                      labelText: context.l10n.logsFormSpeciesOptional,
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.forest),
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(context.l10n.logsNotSelected),
                      ),
                      ..._availableSpecies.map((species) {
                        return DropdownMenuItem<String>(
                          value: species,
                          child: Text(species),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedSpecies = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: context.l10n.logsSpeciesAddTitle,
                  onPressed: _showAddSpeciesDialog,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.logsLocationLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (_latitude != null && _longitude != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.blue),
                  title: Text(
                    'Lat: ${_latitude!.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  subtitle: Text(
                    'Lon: ${_longitude!.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _removeLocation,
                  ),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                icon: _isLoadingLocation
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  _isLoadingLocation
                      ? context.l10n.logsFormLocating
                      : context.l10n.logsFormAddCurrentLocation,
                ),
              ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: context.l10n.logsFormNotesOptional,
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
                helperText: context.l10n.logsFormNotesHelper,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveEntry,
              icon: const Icon(Icons.save),
              label: Text(context.l10n.commonSave),
              style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
            ),
          ],
        ),
      ),
    );
  }
}
