class Country {
  const Country({
    required this.code,
    required this.name,
    required this.region,
    required this.population,
    this.officialName,
    this.capital,
    this.area,
    this.flagUrl,
    this.languages = const [],
    this.currencies = const [],
    this.borders = const [],
  });

  final String code;
  final String name;
  final String region;
  final int population;
  final String? officialName;
  final String? capital;
  final double? area;
  final String? flagUrl;
  final List<String> languages;
  final List<String> currencies;
  final List<String> borders;

  /// Real APIs often leave fields out, so everything except `cca3` is optional.
  factory Country.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as Map<String, dynamic>?;
    final capitals = (json['capital'] as List?) ?? [];
    final flags = json['flags'] as Map<String, dynamic>?;
    final languages = json['languages'] as Map<String, dynamic>?;
    final currencies = json['currencies'] as Map<String, dynamic>?;
    final borders = (json['borders'] as List?) ?? [];

    return Country(
      code: json['cca3'] as String,
      name: (name?['common'] ?? 'Unknown') as String,
      officialName: name?['official'] as String?,
      capital: capitals.isEmpty ? null : capitals.first as String,
      region: (json['region'] ?? '') as String,
      population: (json['population'] as num?)?.toInt() ?? 0,
      area: (json['area'] as num?)?.toDouble(),
      flagUrl: flags?['png'] as String?,
      languages: languages?.values.map((value) => value as String).toList() ?? [],
      currencies: currencies?.values
              .map((item) => (item as Map<String, dynamic>)['name'])
              .whereType<String>()
              .toList() ??
          [],
      borders: borders.map((code) => code as String).toList(),
    );
  }

  /// Same shape as the API response, so `fromJson` can read it back
  /// when we load the favorites from the device.
  Map<String, dynamic> toJson() => {
        'cca3': code,
        'name': {'common': name, 'official': officialName},
        'capital': capital == null ? [] : [capital],
        'region': region,
        'population': population,
        'area': area,
        'flags': {'png': flagUrl},
        'languages': {for (final language in languages) language: language},
        'currencies': {
          for (final currency in currencies) currency: {'name': currency},
        },
        'borders': borders,
      };

  String get populationLabel => _withCommas(population);

  String? get areaLabel =>
      area == null ? null : '${_withCommas(area!.round())} km²';
}

String _withCommas(int value) => value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
