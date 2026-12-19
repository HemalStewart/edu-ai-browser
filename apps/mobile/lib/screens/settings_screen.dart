import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _geminiKeyCtrl;
  late TextEditingController _openAiKeyCtrl;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>().settings;
    _geminiKeyCtrl = TextEditingController(text: settings.geminiApiKey);
    _openAiKeyCtrl = TextEditingController(text: settings.openAiApiKey);
  }

  @override
  void dispose() {
    _geminiKeyCtrl.dispose();
    _openAiKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProv = context.watch<SettingsProvider>();
    final settings = settingsProv.settings;
    final p = AppTheme.of(context);

    return Scaffold(
      backgroundColor: p.canvas,
      appBar: AppBar(
        title: const Text("Settings & AI Config"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: p.line, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              borderRadius: 12,
              border: Border.all(
                color: (settingsProv.isDemoActive ? p.warn : p.ok).withValues(alpha: 0.45),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        settingsProv.isDemoActive
                            ? Icons.offline_bolt_outlined
                            : Icons.cloud_done_outlined,
                        color: settingsProv.isDemoActive ? p.warn : p.ok,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "BACKEND & DEMO MODE",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: settingsProv.isDemoActive ? p.warn : p.ok,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: (settingsProv.isDemoActive ? p.warn : p.ok).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          settings.demoMode
                              ? "Demo Forced"
                              : (!settings.hasActiveApiKey ? "Auto Demo" : "Live AI"),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: settingsProv.isDemoActive ? p.warn : p.ok,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      "Enable Demo Mode",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.fg),
                    ),
                    subtitle: Text(
                      "Simulate AI Tutor responses locally without calling Gemini or OpenAI. Also activates automatically when no API key is set or offline.",
                      style: TextStyle(fontSize: 12, color: p.fg3),
                    ),
                    value: settings.demoMode,
                    onChanged: (_) => settingsProv.toggleDemoMode(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.psychology, color: p.fg, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "AI MODEL & API KEYS",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: p.fg3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        "Active Provider",
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.fg),
                      ),
                      const Spacer(),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'gemini', label: Text("Gemini")),
                          ButtonSegment(value: 'openai', label: Text("OpenAI")),
                        ],
                        selected: {settings.aiProvider},
                        onSelectionChanged: (val) {
                          settingsProv.updateSettings(aiProvider: val.first);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _geminiKeyCtrl,
                    obscureText: true,
                    style: TextStyle(color: p.fg, fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: "Google Gemini API Key",
                      hintText: "Enter your Gemini API key",
                      isDense: true,
                    ),
                    onChanged: (val) {
                      settingsProv.updateSettings(geminiApiKey: val.trim());
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _openAiKeyCtrl,
                    obscureText: true,
                    style: TextStyle(color: p.fg, fontSize: 13),
                    decoration: const InputDecoration(
                      labelText: "OpenAI API Key",
                      hintText: "Enter your OpenAI API key",
                      isDense: true,
                    ),
                    onChanged: (val) {
                      settingsProv.updateSettings(openAiApiKey: val.trim());
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.verified_user_outlined, color: p.ok, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "ACADEMIC INTEGRITY",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: p.ok,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      "Socratic Integrity Mode",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.fg),
                    ),
                    subtitle: Text(
                      "Instructs the AI Tutor to guide with questions and hints rather than giving direct homework solutions.",
                      style: TextStyle(fontSize: 12, color: p.fg3),
                    ),
                    value: settings.integrityMode,
                    onChanged: (_) => settingsProv.toggleIntegrityMode(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.palette_outlined, color: p.fg, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "APPEARANCE & PREFERENCES",
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: p.fg3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "App Theme",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.fg),
                        ),
                      ),
                      DropdownButton<ThemeMode>(
                        value: settings.themeMode,
                        dropdownColor: p.card,
                        style: TextStyle(fontFamily: AppTheme.fontFamily, color: p.fg, fontSize: 13),
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: ThemeMode.dark, child: Text("OLED Dark")),
                          DropdownMenuItem(value: ThemeMode.light, child: Text("Plain White Light")),
                          DropdownMenuItem(value: ThemeMode.system, child: Text("System")),
                        ],
                        onChanged: (mode) {
                          if (mode != null) {
                            settingsProv.updateSettings(themeMode: mode);
                          }
                        },
                      ),
                    ],
                  ),
                  Divider(height: 24, color: p.line),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Search Engine",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.fg),
                        ),
                      ),
                      DropdownButton<String>(
                        value: settings.defaultSearchEngine,
                        dropdownColor: p.card,
                        style: TextStyle(fontFamily: AppTheme.fontFamily, color: p.fg, fontSize: 13),
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(value: "google", child: Text("Google")),
                          DropdownMenuItem(value: "bing", child: Text("Bing")),
                          DropdownMenuItem(value: "duckduckgo", child: Text("DuckDuckGo")),
                          DropdownMenuItem(value: "wikipedia", child: Text("Wikipedia")),
                          DropdownMenuItem(value: "perplexity", child: Text("Perplexity")),
                        ],
                        onChanged: (engine) {
                          if (engine != null) {
                            settingsProv.updateSettings(defaultSearchEngine: engine);
                          }
                        },
                      ),
                    ],
                  ),
                  Divider(height: 24, color: p.line),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      "Restore open tabs on startup",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.fg),
                    ),
                    value: settings.restoreSession,
                    onChanged: (val) => settingsProv.updateSettings(restoreSession: val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
