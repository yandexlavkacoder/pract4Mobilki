import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../data/country.dart';
import '../data/country_api.dart';

class AtlasPage extends StatefulWidget {
  const AtlasPage({required this.api, required this.hasApiKey, super.key});

  final CountryApi api;
  final bool hasApiKey;

  @override
  State<AtlasPage> createState() => _AtlasPageState();
}

class _AtlasPageState extends State<AtlasPage> {
  final _query = TextEditingController(text: 'JP');
  CancelToken? _cancelToken;
  Future<List<Country>>? _results;
  String _lastQuery = 'JP';
  String? _inputError;

  @override
  void initState() {
    super.initState();
    if (widget.hasApiKey) _results = _fetch(_lastQuery);
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _search(String input) {
    final name = input.trim();
    if (name.isEmpty) {
      setState(() => _inputError = 'Введите название страны или ISO-код.');
      return;
    }

    FocusScope.of(context).unfocus();
    _query.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    setState(() {
      _inputError = null;
      _lastQuery = name;
      _results = _fetch(name);
    });
  }

  Future<List<Country>> _fetch(String name) {
    _cancelToken?.cancel();
    final token = CancelToken();
    _cancelToken = token;
    return widget.api.search(name, cancelToken: token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Атлас стран'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Введите название страны на английском или её ISO-код.',
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _query,
                  enabled: widget.hasApiKey,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: 'Страна',
                    hintText: 'Japan или JP',
                    border: const OutlineInputBorder(),
                    errorText: _inputError,
                  ),
                  onSubmitted: _search,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: widget.hasApiKey
                      ? () => _search(_query.text)
                      : null,
                  icon: const Icon(Icons.search),
                  label: const Text('Найти'),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (label, code) in const [
                      ('Япония', 'JP'),
                      ('Франция', 'FR'),
                      ('Бразилия', 'BR'),
                    ])
                      ActionChip(
                        label: Text(label),
                        onPressed: widget.hasApiKey
                            ? () => _search(code)
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!widget.hasApiKey)
                  const Text(
                    'Укажите ключ API Ninjas в api_keys.local.json и запустите run.cmd.',
                  )
                else
                  FutureBuilder<List<Country>>(
                    future: _results,
                    builder: _buildResults,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    AsyncSnapshot<List<Country>> snapshot,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const LinearProgressIndicator(semanticsLabel: 'Загрузка');
    }
    if (snapshot.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_errorMessage(snapshot.error)),
          TextButton(
            onPressed: () => _search(_lastQuery),
            child: const Text('Повторить'),
          ),
        ],
      );
    }
    final countries = snapshot.data ?? [];
    if (countries.isEmpty) {
      return Text('По запросу «$_lastQuery» ничего не найдено.');
    }
    return Column(
      children: [
        for (final country in countries)
          _CountryCard(key: ValueKey(country.code), country: country),
      ],
    );
  }

  String _errorMessage(Object? error) {
    if (error is FormatException) return 'Сервис вернул некорректные данные.';
    final status = error is DioException ? error.response?.statusCode : null;
    return switch (status) {
      400 => 'Проверьте название страны или ISO-код.',
      401 || 403 => 'Проверьте ключ API Ninjas в файле api_keys.local.json.',
      429 => 'Лимит запросов исчерпан. Попробуйте позже.',
      _ => 'Не удалось загрузить данные. Повторите запрос.',
    };
  }
}

class _CountryCard extends StatelessWidget {
  const _CountryCard({required this.country, super.key});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: CircleAvatar(child: Text(country.code)),
        title: Text(country.name),
        subtitle: Text('Столица · ${country.capital ?? '—'}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          _detail('Регион', country.region ?? '—'),
          _detail('Валюта', country.currency ?? '—'),
          _detail('Население', _formatNumber(country.population, 'чел.')),
          _detail('Площадь', _formatNumber(country.area, 'км²')),
        ],
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  String _formatNumber(num? value, String unit) {
    if (value == null) return '—';
    final number = value
        .toStringAsFixed(0)
        .replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ' ');
    return '$number $unit';
  }
}
