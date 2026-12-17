// ignore_for_file: file_names

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/proxy/generated/CoreProxyClients.g.dart';
import '../../../../core/proxy/generated/CoreProxyModels.g.dart' as core_proxy;
import 'package:operit2/l10n/AppLocalization.dart';
import '../components/SettingsSatinControls.dart';

/// Switches for the built-in system prompt and each tool's catalog entry.
class SystemPromptSettingsCard extends StatefulWidget {
  const SystemPromptSettingsCard({super.key, required this.clients});

  final GeneratedCoreProxyClients clients;

  @override
  State<SystemPromptSettingsCard> createState() =>
      _SystemPromptSettingsCardState();
}

class _SystemPromptSettingsCardState extends State<SystemPromptSettingsCard> {
  Future<_PromptSettings>? _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_PromptSettings> _load() async {
    final preferences = widget.clients.preferencesApiPreferences;
    final sections = await preferences.getSystemPromptSectionSettings();
    final tools = await preferences.manageableToolPrompts(useEnglish: false);
    final visibility = await preferences.getToolPromptVisibilityMap();
    return _PromptSettings(
      sections: sections,
      tools: tools,
      visibility: visibility,
    );
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _setSection(String section, bool enabled) async {
    await widget.clients.preferencesApiPreferences.saveSystemPromptSection(
      section: section,
      enabled: enabled,
    );
    _reload();
  }

  Future<void> _setSections(bool enabled) async {
    final settings = enabled
        ? _allSections(true)
        : _allSections(false);
    await widget.clients.preferencesApiPreferences
        .saveSystemPromptSectionSettings(settings: settings);
    _reload();
  }

  Future<void> _setTool(String name, bool enabled) async {
    await widget.clients.preferencesApiPreferences.saveToolPromptVisibility(
      toolName: name,
      isVisible: enabled,
    );
    _reload();
  }

  Future<void> _setTools(List<core_proxy.ManageableToolPrompt> tools, bool enabled) async {
    if (enabled) {
      await widget.clients.preferencesApiPreferences.saveToolPromptVisibilityMap(
        visibilityMap: const <String, bool>{},
      );
    } else {
      await widget.clients.preferencesApiPreferences.saveToolPromptVisibilityMap(
        visibilityMap: {for (final tool in tools) tool.name: false},
      );
    }
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<_PromptSettings>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SatinSectionCard(
            icon: Icons.notes_outlined,
            title: l10n.settingsSystemPromptsTitle,
            children: <Widget>[
              Text(l10n.settingsSystemPromptsLoadFailed),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _reload,
                  child: Text(l10n.retry),
                ),
              ),
            ],
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return SatinSectionCard(
            icon: Icons.notes_outlined,
            title: l10n.settingsSystemPromptsTitle,
            children: <Widget>[
              LinearProgressIndicator(),
            ],
          );
        }
        final sections = _sectionRows(l10n);
        return Column(
          children: <Widget>[
            SatinSectionCard(
              icon: Icons.notes_outlined,
              title: l10n.settingsSystemPromptsTitle,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text(
                    l10n.settingsSystemPromptsDescription,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Row(
                  children: <Widget>[
                    TextButton(
                      onPressed: () => unawaited(_setSections(true)),
                      child: Text(l10n.settingsSystemPromptsAllOn),
                    ),
                    TextButton(
                      onPressed: () => unawaited(_setSections(false)),
                      child: Text(l10n.settingsSystemPromptsAllOff),
                    ),
                  ],
                ),
                for (final row in sections)
                  SatinSwitchTile(
                    tileKey: ValueKey('settings.systemPrompt.${row.id}'),
                    icon: row.icon,
                    title: row.title,
                    subtitle: row.subtitle,
                    value: row.value(data.sections),
                    onChanged: (value) => unawaited(_setSection(row.id, value)),
                  ),
              ],
            ),
            SatinCollapsibleSectionCard(
              icon: Icons.build_outlined,
              title: l10n.settingsSystemPromptsToolsTitle,
              initiallyExpanded: false,
              summaryChip: '${data.tools.where((tool) => data.visibility[tool.name] != false).length}/${data.tools.length}',
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Text(
                    l10n.settingsSystemPromptsToolsDescription,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Row(
                  children: <Widget>[
                    TextButton(
                      onPressed: () => unawaited(_setTools(data.tools, true)),
                      child: Text(l10n.settingsSystemPromptsAllOn),
                    ),
                    TextButton(
                      onPressed: () => unawaited(_setTools(data.tools, false)),
                      child: Text(l10n.settingsSystemPromptsAllOff),
                    ),
                  ],
                ),
                for (final tool in data.tools)
                  SatinSwitchTile(
                    tileKey: ValueKey('settings.systemPrompt.tool.${tool.name}'),
                    icon: Icons.extension_outlined,
                    title: tool.name,
                    subtitle: tool.description,
                    value: data.visibility[tool.name] != false,
                    onChanged: (value) => unawaited(_setTool(tool.name, value)),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PromptSettings {
  const _PromptSettings({
    required this.sections,
    required this.tools,
    required this.visibility,
  });

  final core_proxy.SystemPromptSectionSettings sections;
  final List<core_proxy.ManageableToolPrompt> tools;
  final Map<String, bool> visibility;
}

class _SectionRow {
  const _SectionRow({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool Function(core_proxy.SystemPromptSectionSettings settings) value;
}

List<_SectionRow> _sectionRows(AppLocalizations l10n) {
  return <_SectionRow>[
    _SectionRow(
      id: 'characterIntro',
      icon: Icons.badge_outlined,
      title: l10n.settingsSystemPromptsCharacterIntro,
      subtitle: l10n.settingsSystemPromptsCharacterIntroDescription,
      value: (settings) => settings.characterIntro,
    ),
    _SectionRow(
      id: 'workspace',
      icon: Icons.folder_outlined,
      title: l10n.settingsSystemPromptsWorkspace,
      subtitle: l10n.settingsSystemPromptsWorkspaceDescription,
      value: (settings) => settings.workspace,
    ),
    _SectionRow(
      id: 'toolUsage',
      icon: Icons.code_outlined,
      title: l10n.settingsSystemPromptsToolUsage,
      subtitle: l10n.settingsSystemPromptsToolUsageDescription,
      value: (settings) => settings.toolUsage,
    ),
    _SectionRow(
      id: 'packageSystem',
      icon: Icons.inventory_2_outlined,
      title: l10n.settingsSystemPromptsPackageSystem,
      subtitle: l10n.settingsSystemPromptsPackageSystemDescription,
      value: (settings) => settings.packageSystem,
    ),
    _SectionRow(
      id: 'availableTools',
      icon: Icons.handyman_outlined,
      title: l10n.settingsSystemPromptsAvailableTools,
      subtitle: l10n.settingsSystemPromptsAvailableToolsDescription,
      value: (settings) => settings.availableTools,
    ),
    _SectionRow(
      id: 'attachments',
      icon: Icons.attach_file_outlined,
      title: l10n.settingsSystemPromptsAttachments,
      subtitle: l10n.settingsSystemPromptsAttachmentsDescription,
      value: (settings) => settings.attachments,
    ),
    _SectionRow(
      id: 'pluginSections',
      icon: Icons.extension_outlined,
      title: l10n.settingsSystemPromptsPluginSections,
      subtitle: l10n.settingsSystemPromptsPluginSectionsDescription,
      value: (settings) => settings.pluginSections,
    ),
  ];
}

core_proxy.SystemPromptSectionSettings _allSections(bool enabled) {
  return core_proxy.SystemPromptSectionSettings(
    characterIntro: enabled,
    workspace: enabled,
    toolUsage: enabled,
    packageSystem: enabled,
    availableTools: enabled,
    attachments: enabled,
    pluginSections: enabled,
  );
}
