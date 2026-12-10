class Country {
  const Country({
    required this.code,
    required this.name,
    this.capital,
    this.region,
    this.population,
    this.area,
    this.currency,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final code = json['iso2'];
    final name = json['name'];
    if (code is! String || code.isEmpty || name is! String || name.isEmpty) {
      throw const FormatException('Country name or ISO code is missing');
    }

    final currency = json['currency'];
    final populationThousands = _read<num>(json['population']);
    return Country(
      code: code,
      name: name,
      capital: _read<String>(json['capital']),
      region: _read<String>(json['region']),
      population: populationThousands == null
          ? null
          : (populationThousands * 1000).round(),
      area: _read<num>(json['surface_area']),
      currency: currency is Map ? _read<String>(currency['code']) : null,
    );
  }

  static T? _read<T>(Object? value) => value is T ? value : null;

  final String code;
  final String name;
  final String? capital;
  final String? region;
  final int? population;
  final num? area;
  final String? currency;
}
