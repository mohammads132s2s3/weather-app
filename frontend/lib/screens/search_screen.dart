import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/weather.dart';
import '../providers/settings_provider.dart';
import '../providers/weather_provider.dart';
import '../services/weather_api.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../utils/text.dart';
import '../widgets/weather_illustration.dart';
import '../widgets/aria_controls.dart';
import '../widgets/bento_card.dart';
import '../widgets/state_views.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.saveOnSelect = false});

  final bool saveOnSelect;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final WeatherApi _searchApi = WeatherApi();

  Timer? _debounce;
  int _searchVersion = 0;

  bool _loading = false;
  bool _searchingCities = false;

  WeatherData? _result;
  String? _error;
  String? _suggestionError;

  List<CitySuggestion> _suggestions = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchApi.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();

    final query = value.trim();
    _searchVersion++;

    setState(() {
      _suggestions = [];
      _suggestionError = null;
      _result = null;
      _error = null;
    });

    if (query.length < 2) {
      setState(() => _searchingCities = false);
      return;
    }

    final version = _searchVersion;

    _debounce = Timer(
      const Duration(milliseconds: 450),
      () => _loadSuggestions(query, version),
    );
  }

  Future<void> _loadSuggestions(String query, int version) async {
    if (!mounted) return;

    setState(() => _searchingCities = true);

    try {
      final cities = await _searchApi.searchCities(query);

      if (!mounted || version != _searchVersion) return;

      setState(() {
        _suggestions = cities;
        _suggestionError = null;
      });
    } on ApiException catch (e) {
      if (!mounted || version != _searchVersion) return;

      setState(() {
        _suggestions = [];
        _suggestionError = e.message;
      });
    } finally {
      if (mounted && version == _searchVersion) {
        setState(() => _searchingCities = false);
      }
    }
  }

  Future<void> _search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;

    _debounce?.cancel();
    _searchVersion++;

    setState(() {
      _loading = true;
      _searchingCities = false;
      _suggestions = [];
      _suggestionError = null;
      _result = null;
      _error = null;
    });

    FocusScope.of(context).unfocus();

    try {
      final data = await context.read<WeatherProvider>().lookup(q);

      if (mounted) {
        setState(() => _result = data);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _selectCity(CitySuggestion city) async {
    _controller.text = city.displayName;
    await _search(city.searchQuery);
  }

  Future<void> _open(WeatherData data) async {
    final provider = context.read<WeatherProvider>();

    await provider.useWeather(data);

    if (widget.saveOnSelect && !provider.isSaved(data.city)) {
      provider.toggleSaved(data);
    }

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final wp = context.watch<WeatherProvider>();
    final u = context.watch<SettingsProvider>().units;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: p.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: p.shadow,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: p.muted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                autofocus: true,
                                textInputAction: TextInputAction.search,
                                onChanged: _onQueryChanged,
                                onSubmitted: _search,
                                style: AppText.body(p, size: 16),
                                cursorColor: p.accent,
                                decoration: InputDecoration.collapsed(
                                  hintText: 'Search city',
                                  hintStyle: AppText.body(
                                    p,
                                    size: 16,
                                    color: p.muted,
                                  ),
                                ),
                              ),
                            ),
                            if (_controller.text.isNotEmpty)
                              IconButton(
                                tooltip: 'Clear',
                                onPressed: () {
                                  _controller.clear();
                                  _onQueryChanged('');
                                },
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: p.muted,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    AriaButton(
                      label: 'Cancel',
                      filled: false,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (_searchingCities)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),

                if (_suggestions.isNotEmpty) ...[
                  Text('Suggested cities', style: AppText.label(p)),
                  const SizedBox(height: 8),
                  BentoCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (int i = 0; i < _suggestions.length; i++) ...[
                          ListTile(
                            leading: Icon(
                              Icons.location_on_outlined,
                              color: p.accent,
                            ),
                            title: Text(
                              _suggestions[i].name,
                              style: AppText.body(p, weight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              [
                                if (_suggestions[i].state != null &&
                                    _suggestions[i].state!.isNotEmpty)
                                  _suggestions[i].state!,
                                if (_suggestions[i].country != null &&
                                    _suggestions[i].country!.isNotEmpty)
                                  _suggestions[i].country!,
                              ].join(', '),
                              style: AppText.label(p),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 15,
                              color: p.muted,
                            ),
                            onTap: () => _selectCity(_suggestions[i]),
                          ),
                          if (i != _suggestions.length - 1)
                            Divider(
                              height: 1,
                              color: p.muted.withValues(alpha: 0.15),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_suggestionError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_suggestionError!, style: AppText.label(p)),
                  ),

                if (_controller.text.trim().length >= 2 &&
                    !_searchingCities &&
                    _suggestions.isEmpty &&
                    _suggestionError == null &&
                    !_loading &&
                    _result == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No matching cities found.',
                      style: AppText.label(p),
                    ),
                  ),

                if (_controller.text.trim().isEmpty &&
                    wp.recent.isNotEmpty) ...[
                  Text('Recent', style: AppText.label(p)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in wp.recent)
                        AriaButton(
                          label: r,
                          background: p.card,
                          foreground: p.text,
                          shadow: true,
                          weight: FontWeight.w500,
                          onPressed: () {
                            _controller.text = r;
                            _search(r);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                if (_loading)
                  const BentoCard(
                    child: Column(
                      children: [
                        Skeleton(height: 20),
                        SizedBox(height: 12),
                        Skeleton(height: 20),
                      ],
                    ),
                  )
                else if (_error != null)
                  ErrorStateCard(
                    message: _error!,
                    onRetry: () => _search(_controller.text),
                  )
                else if (_result != null)
                  _ResultCard(
                    data: _result!,
                    temp: u.degrees(_result!.tempC),
                    saved: wp.isSaved(_result!.city),
                    onOpen: () => _open(_result!),
                    onToggleSave: () => wp.toggleSaved(_result!),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.data,
    required this.temp,
    required this.saved,
    required this.onOpen,
    required this.onToggleSave,
  });

  final WeatherData data;
  final String temp;
  final bool saved;
  final VoidCallback onOpen;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final p = context.pal;

    return BentoCard(
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Icon(iconFor(data.conditionId), color: p.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.city,
                  style: AppText.body(p, weight: FontWeight.w600),
                ),
                Text(
                  '${data.country == null ? '' : '${data.country} · '}${sentenceCase(data.description)}',
                  style: AppText.label(p),
                ),
              ],
            ),
          ),
          Text(temp, style: AppText.value(p)),
          IconButton(
            tooltip: saved ? 'Remove from saved locations' : 'Save location',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: onToggleSave,
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: p.accent,
            ),
          ),
        ],
      ),
    );
  }
}
