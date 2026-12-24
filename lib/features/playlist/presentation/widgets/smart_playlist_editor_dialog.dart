import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:isar_community/isar.dart';
import 'package:pyro_music/core/database/isar/entities/track_entity.dart';
import 'package:pyro_music/core/models/track_interface.dart';
import 'package:pyro_music/core/models/track_model.dart';

/// Matching strategy for combining smart playlist rules.
enum SmartRuleMatchMode {
  all('满足全部条件'),
  any('满足任一条件');

  final String label;
  const SmartRuleMatchMode(this.label);
}

/// Supported track fields for smart playlist rules.
enum SmartRuleField {
  genre('流派'),
  artist('艺术家'),
  album('专辑'),
  year('年份'),
  durationSeconds('时长(秒)'),
  playCount('播放次数'),
  isFavorite('是否收藏');

  final String label;
  const SmartRuleField(this.label);

  bool get isNumeric =>
      this == SmartRuleField.year ||
      this == SmartRuleField.durationSeconds ||
      this == SmartRuleField.playCount;

  bool get isBoolean => this == SmartRuleField.isFavorite;

  String get defaultValue => isBoolean ? 'true' : (isNumeric ? '0' : '');

  SmartRuleOperator get defaultOperator {
    if (isBoolean) return SmartRuleOperator.equals;
    if (isNumeric) return SmartRuleOperator.greaterThan;
    return SmartRuleOperator.contains;
  }

  List<SmartRuleOperator> get allowedOperators {
    if (isBoolean) {
      return const [SmartRuleOperator.equals, SmartRuleOperator.notEquals];
    }
    if (isNumeric) {
      return const [
        SmartRuleOperator.equals,
        SmartRuleOperator.notEquals,
        SmartRuleOperator.greaterThan,
        SmartRuleOperator.lessThan,
      ];
    }
    return SmartRuleOperator.values;
  }
}

/// Supported comparison operators for smart playlist rules.
enum SmartRuleOperator {
  contains('包含'),
  equals('等于'),
  greaterThan('大于'),
  lessThan('小于'),
  notEquals('不等于');

  final String label;
  const SmartRuleOperator(this.label);
}

/// Immutable smart playlist rule definition.
@immutable
class SmartPlaylistRule {
  final SmartRuleField field;
  final SmartRuleOperator operator;
  final String value;

  const SmartPlaylistRule({
    required this.field,
    required this.operator,
    required this.value,
  });

  SmartPlaylistRule copyWith({
    SmartRuleField? field,
    SmartRuleOperator? operator,
    String? value,
  }) {
    return SmartPlaylistRule(
      field: field ?? this.field,
      operator: operator ?? this.operator,
      value: value ?? this.value,
    );
  }

  Map<String, dynamic> toJson() => {
        'field': field.name,
        'operator': operator.name,
        'value': value,
      };

  factory SmartPlaylistRule.fromJson(Map<String, dynamic> json) {
    final field = SmartRuleField.values.firstWhere(
      (f) => f.name == json['field'],
      orElse: () => SmartRuleField.genre,
    );
    final op = SmartRuleOperator.values.firstWhere(
      (o) => o.name == json['operator'],
      orElse: () => field.defaultOperator,
    );
    return SmartPlaylistRule(
      field: field,
      operator: op,
      value: json['value']?.toString() ?? field.defaultValue,
    );
  }

  bool matchesTrack(TrackInterface track, {int? playCountOverride}) {
    final model = track is TrackModel ? track : null;
    switch (field) {
      case SmartRuleField.genre:
        final tags = model?.tags?.join(' ') ?? '';
        final metaGenre = model?.platformMetadata['genre']?.toString() ?? '';
        return _compareString('$tags $metaGenre'.trim(), value);
      case SmartRuleField.artist:
        return _compareString(track.artistNames.join(', '), value);
      case SmartRuleField.album:
        return _compareString(track.albumName ?? '', value);
      case SmartRuleField.year:
        final year = model?.publishDate?.year ??
            int.tryParse(model?.platformMetadata['year']?.toString() ?? '');
        return _compareNumber(year, value);
      case SmartRuleField.durationSeconds:
        return _compareNumber(track.durationMs / 1000.0, value);
      case SmartRuleField.playCount:
        final metaCount =
            int.tryParse(model?.platformMetadata['playCount']?.toString() ?? '');
        return _compareNumber(playCountOverride ?? metaCount ?? 0, value);
      case SmartRuleField.isFavorite:
        final target = value.toLowerCase() == 'true';
        return operator == SmartRuleOperator.notEquals
            ? track.isFavorite != target
            : track.isFavorite == target;
    }
  }

  bool matchesEntity(TrackEntity entity) {
    switch (field) {
      case SmartRuleField.genre:
        return _compareString(entity.platformMetadata ?? '', value);
      case SmartRuleField.artist:
        return _compareString((entity.artistNames ?? const []).join(', '), value);
      case SmartRuleField.album:
        return _compareString(entity.albumName ?? '', value);
      case SmartRuleField.year:
        return _compareNumber(entity.createdAt.year, value);
      case SmartRuleField.durationSeconds:
        return _compareNumber(entity.durationMs / 1000.0, value);
      case SmartRuleField.playCount:
        return _compareNumber(entity.playCount, value);
      case SmartRuleField.isFavorite:
        final target = value.toLowerCase() == 'true';
        return operator == SmartRuleOperator.notEquals
            ? entity.isFavorite != target
            : entity.isFavorite == target;
    }
  }

  bool _compareString(String candidate, String rawTarget) {
    final target = rawTarget.trim().toLowerCase();
    if (target.isEmpty) return true;
    final actual = candidate.toLowerCase();
    switch (operator) {
      case SmartRuleOperator.contains:
        return actual.contains(target);
      case SmartRuleOperator.equals:
        return actual == target;
      case SmartRuleOperator.notEquals:
        return actual != target && !actual.contains(target);
      case SmartRuleOperator.greaterThan:
        return actual.compareTo(target) > 0;
      case SmartRuleOperator.lessThan:
        return actual.compareTo(target) < 0;
    }
  }

  bool _compareNumber(num? actual, String rawTarget) {
    final trimmed = rawTarget.trim();
    if (trimmed.isEmpty) return true;
    final target = num.tryParse(trimmed);
    if (target == null) return false;
    if (actual == null) return false;
    switch (operator) {
      case SmartRuleOperator.equals:
        return actual == target;
      case SmartRuleOperator.notEquals:
        return actual != target;
      case SmartRuleOperator.greaterThan:
        return actual > target;
      case SmartRuleOperator.lessThan:
        return actual < target;
      case SmartRuleOperator.contains:
        return actual.toString().contains(trimmed);
    }
  }
}

/// Complete configuration returned by [SmartPlaylistEditorDialog].
@immutable
class SmartPlaylistConfig {
  final String name;
  final String description;
  final SmartRuleMatchMode matchMode;
  final List<SmartPlaylistRule> rules;

  const SmartPlaylistConfig({
    required this.name,
    this.description = '',
    this.matchMode = SmartRuleMatchMode.all,
    this.rules = const [],
  });

  bool matchesTrack(TrackInterface track) {
    if (rules.isEmpty) return true;
    if (matchMode == SmartRuleMatchMode.all) {
      return rules.every((rule) => rule.matchesTrack(track));
    }
    return rules.any((rule) => rule.matchesTrack(track));
  }

  bool matchesEntity(TrackEntity entity) {
    if (rules.isEmpty) return true;
    if (matchMode == SmartRuleMatchMode.all) {
      return rules.every((rule) => rule.matchesEntity(entity));
    }
    return rules.any((rule) => rule.matchesEntity(entity));
  }

  List<TrackInterface> filterTracks(List<TrackInterface> tracks) {
    if (rules.isEmpty) return tracks;
    return tracks.where(matchesTrack).toList();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'matchMode': matchMode.name,
        'rules': rules.map((r) => r.toJson()).toList(),
      };

  factory SmartPlaylistConfig.fromJson(Map<String, dynamic> json) {
    final mode = SmartRuleMatchMode.values.firstWhere(
      (m) => m.name == json['matchMode'],
      orElse: () => SmartRuleMatchMode.all,
    );
    final rawRules = json['rules'];
    final rules = rawRules is List
        ? rawRules
            .whereType<Map<String, dynamic>>()
            .map(SmartPlaylistRule.fromJson)
            .toList()
        : <SmartPlaylistRule>[];
    return SmartPlaylistConfig(
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      matchMode: mode,
      rules: rules,
    );
  }
}

class _EditableRuleRow {
  SmartRuleField field;
  SmartRuleOperator operator;
  final TextEditingController controller;
  final String keyId;

  _EditableRuleRow({
    required this.keyId,
    required this.field,
    required this.operator,
    required String value,
  }) : controller = TextEditingController(text: value);

  SmartPlaylistRule toRule() => SmartPlaylistRule(
        field: field,
        operator: operator,
        value: controller.text.trim(),
      );

  void dispose() {
    controller.dispose();
  }
}

/// Feishin-inspired adaptive Material 3 smart playlist editor dialog.
class SmartPlaylistEditorDialog extends StatefulWidget {
  final SmartPlaylistConfig? initialConfig;
  final List<TrackInterface> previewTracks;

  const SmartPlaylistEditorDialog({
    super.key,
    this.initialConfig,
    this.previewTracks = const [],
  });

  /// Shows the dialog and returns the saved [SmartPlaylistConfig], or null if canceled.
  static Future<SmartPlaylistConfig?> show(
    BuildContext context, {
    SmartPlaylistConfig? initialConfig,
    List<TrackInterface> previewTracks = const [],
  }) {
    return showDialog<SmartPlaylistConfig>(
      context: context,
      barrierDismissible: true,
      builder: (context) => SmartPlaylistEditorDialog(
        initialConfig: initialConfig,
        previewTracks: previewTracks,
      ),
    );
  }

  @override
  State<SmartPlaylistEditorDialog> createState() =>
      _SmartPlaylistEditorDialogState();
}

class _SmartPlaylistEditorDialogState extends State<SmartPlaylistEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late SmartRuleMatchMode _matchMode;
  final List<_EditableRuleRow> _ruleRows = [];
  int _nextRowId = 0;

  int? _previewCount;
  bool _isCounting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialConfig;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _descriptionController =
        TextEditingController(text: initial?.description ?? '');
    _matchMode = initial?.matchMode ?? SmartRuleMatchMode.all;

    if (initial != null && initial.rules.isNotEmpty) {
      for (final rule in initial.rules) {
        _ruleRows.add(
          _EditableRuleRow(
            keyId: 'rule_${_nextRowId++}',
            field: rule.field,
            operator: rule.operator,
            value: rule.value,
          ),
        );
      }
    } else {
      _addRule(triggerPreview: false);
    }

    _recomputePreviewCount();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    for (final row in _ruleRows) {
      row.dispose();
    }
    super.dispose();
  }

  SmartPlaylistConfig _buildCurrentConfig() {
    return SmartPlaylistConfig(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      matchMode: _matchMode,
      rules: _ruleRows.map((row) => row.toRule()).toList(),
    );
  }

  void _addRule({bool triggerPreview = true}) {
    setState(() {
      _ruleRows.add(
        _EditableRuleRow(
          keyId: 'rule_${_nextRowId++}',
          field: SmartRuleField.genre,
          operator: SmartRuleOperator.contains,
          value: '',
        ),
      );
    });
    if (triggerPreview) {
      _recomputePreviewCount();
    }
  }

  void _removeRule(int index) {
    setState(() {
      final removed = _ruleRows.removeAt(index);
      removed.dispose();
    });
    _recomputePreviewCount();
  }

  Future<void> _recomputePreviewCount() async {
    final config = _buildCurrentConfig();
    if (widget.previewTracks.isNotEmpty) {
      final matched = config.filterTracks(widget.previewTracks).length;
      if (mounted) {
        setState(() {
          _previewCount = matched;
          _isCounting = false;
        });
      }
      return;
    }

    if (GetIt.instance.isRegistered<Isar>()) {
      if (mounted) {
        setState(() => _isCounting = true);
      }
      try {
        final isar = GetIt.instance<Isar>();
        final entities = await isar.trackEntitys.where().findAll();
        final matched = entities.where(config.matchesEntity).length;
        if (mounted) {
          setState(() {
            _previewCount = matched;
            _isCounting = false;
          });
        }
        return;
      } catch (e) {
        debugPrint('SmartPlaylistEditorDialog preview count failed: $e');
      }
    }

    if (mounted) {
      setState(() {
        _previewCount = 0;
        _isCounting = false;
      });
    }
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final config = _buildCurrentConfig();
    debugPrint(
      'SmartPlaylistEditorDialog saved "${config.name}" '
      '(${config.matchMode.name}, ${config.rules.length} rules)',
    );
    Navigator.of(context).pop(config);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: colorScheme.surfaceContainerHigh,
      surfaceTintColor: colorScheme.surfaceTint,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 720),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.tertiary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.auto_awesome,
                        color: colorScheme.onPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.initialConfig == null
                                ? '新建智能歌单'
                                : '编辑智能歌单规则',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '根据动态条件自动筛选曲目',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      tooltip: '关闭',
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name & Description
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: '歌单名称',
                          hintText: '例如：深夜爵士 / 高频最爱',
                          prefixIcon: const Icon(Icons.queue_music_outlined),
                          filled: true,
                          fillColor: isDark
                              ? colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.45)
                              : colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '请输入歌单名称';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 2,
                        minLines: 1,
                        decoration: InputDecoration(
                          labelText: '歌单描述（可选）',
                          hintText: '补充说明此智能歌单的筛选思路',
                          prefixIcon: const Icon(Icons.notes_outlined),
                          filled: true,
                          fillColor: isDark
                              ? colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.45)
                              : colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Match Mode SegmentedButton
                      Text(
                        '匹配模式',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<SmartRuleMatchMode>(
                          segments: const [
                            ButtonSegment<SmartRuleMatchMode>(
                              value: SmartRuleMatchMode.all,
                              label: Text('满足全部条件'),
                              icon: Icon(Icons.join_inner, size: 18),
                            ),
                            ButtonSegment<SmartRuleMatchMode>(
                              value: SmartRuleMatchMode.any,
                              label: Text('满足任一条件'),
                              icon: Icon(Icons.join_full, size: 18),
                            ),
                          ],
                          selected: {_matchMode},
                          onSelectionChanged: (selection) {
                            setState(() {
                              _matchMode = selection.first;
                            });
                            _recomputePreviewCount();
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Rules Header + Preview Chip
                      Row(
                        children: [
                          Text(
                            '筛选规则',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          _buildPreviewCountChip(context),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Dynamic Rules List
                      if (_ruleRows.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: Text(
                            '当前无筛选规则，将匹配全部曲目。点击下方按钮添加规则。',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        Column(
                          children: [
                            for (var i = 0; i < _ruleRows.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _buildRuleRow(context, i, _ruleRows[i]),
                              ),
                          ],
                        ),

                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _addRule,
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          label: const Text('+ 添加规则'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1),

              // Actions Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _handleSave,
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('保存'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewCountChip(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final countText = _isCounting
        ? '计算中...'
        : '匹配 ${_previewCount ?? 0} 首曲目';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isCounting)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.onSecondaryContainer,
              ),
            )
          else
            Icon(
              Icons.music_note_rounded,
              size: 14,
              color: colorScheme.onSecondaryContainer,
            ),
          const SizedBox(width: 5),
          Text(
            countText,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleRow(
    BuildContext context,
    int index,
    _EditableRuleRow row,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final allowedOperators = row.field.allowedOperators;
    if (!allowedOperators.contains(row.operator)) {
      row.operator = row.field.defaultOperator;
    }

    return Container(
      key: ValueKey(row.keyId),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 430;
          final fieldDropdown = DropdownButtonFormField<SmartRuleField>(
            initialValue: row.field,
            isExpanded: true,
            decoration: _ruleInputDecoration(context, '字段'),
            items: SmartRuleField.values
                .map(
                  (field) => DropdownMenuItem(
                    value: field,
                    child: Text(
                      field.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (nextField) {
              if (nextField == null) return;
              setState(() {
                final oldWasBool = row.field.isBoolean;
                row.field = nextField;
                if (!nextField.allowedOperators.contains(row.operator)) {
                  row.operator = nextField.defaultOperator;
                }
                if (nextField.isBoolean && !oldWasBool) {
                  row.controller.text = 'true';
                } else if (!nextField.isBoolean && oldWasBool) {
                  row.controller.text = nextField.defaultValue;
                }
              });
              _recomputePreviewCount();
            },
          );

          final operatorDropdown = DropdownButtonFormField<SmartRuleOperator>(
            initialValue: row.operator,
            isExpanded: true,
            decoration: _ruleInputDecoration(context, '条件'),
            items: allowedOperators
                .map(
                  (op) => DropdownMenuItem(
                    value: op,
                    child: Text(
                      op.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (nextOp) {
              if (nextOp == null) return;
              setState(() => row.operator = nextOp);
              _recomputePreviewCount();
            },
          );

          final valueWidget = _buildRuleValueInput(context, row);

          final deleteButton = IconButton(
            onPressed: () => _removeRule(index),
            tooltip: '删除规则',
            icon: Icon(
              Icons.delete_outline,
              color: colorScheme.error,
              size: 20,
            ),
            visualDensity: VisualDensity.compact,
          );

          if (isCompact) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(flex: 3, child: fieldDropdown),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: operatorDropdown),
                    deleteButton,
                  ],
                ),
                const SizedBox(height: 8),
                valueWidget,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 3, child: fieldDropdown),
              const SizedBox(width: 8),
              Expanded(flex: 2, child: operatorDropdown),
              const SizedBox(width: 8),
              Expanded(flex: 3, child: valueWidget),
              const SizedBox(width: 2),
              deleteButton,
            ],
          );
        },
      ),
    );
  }

  Widget _buildRuleValueInput(BuildContext context, _EditableRuleRow row) {
    if (row.field.isBoolean) {
      final currentBool = row.controller.text.toLowerCase() == 'true';
      return DropdownButtonFormField<bool>(
        initialValue: currentBool,
        isExpanded: true,
        decoration: _ruleInputDecoration(context, '值'),
        items: const [
          DropdownMenuItem(value: true, child: Text('是')),
          DropdownMenuItem(value: false, child: Text('否')),
        ],
        onChanged: (val) {
          if (val == null) return;
          setState(() => row.controller.text = val.toString());
          _recomputePreviewCount();
        },
      );
    }

    return TextFormField(
      controller: row.controller,
      keyboardType: row.field.isNumeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      inputFormatters: row.field.isNumeric
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
          : null,
      decoration: _ruleInputDecoration(
        context,
        '值',
        hintText: switch (row.field) {
          SmartRuleField.genre => '如 Rock / Jazz',
          SmartRuleField.artist => '艺术家名',
          SmartRuleField.album => '专辑名',
          SmartRuleField.year => '如 2024',
          SmartRuleField.durationSeconds => '如 180',
          SmartRuleField.playCount => '如 5',
          SmartRuleField.isFavorite => '',
        },
      ),
      onChanged: (_) => _recomputePreviewCount(),
    );
  }

  InputDecoration _ruleInputDecoration(
    BuildContext context,
    String label, {
    String? hintText,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      filled: true,
      fillColor: colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
    );
  }
}
