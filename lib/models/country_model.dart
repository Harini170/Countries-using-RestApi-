class Country {
  final String name;
  final String capital;
  final String region;
  final String flag;
  final int population;
  final double area;
  final String countryCode;
  final List<String>? currencies;
  final List<String>? languages;

  Country({
    required this.name,
    required this.capital,
    required this.region,
    required this.flag,
    required this.population,
    required this.area,
    required this.countryCode,
    this.currencies,
    this.languages,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    final currenciesMap = json['currencies'] as Map<String, dynamic>?;
    final currencies = currenciesMap?.keys.toList();

    final languagesMap = json['languages'] as Map<String, dynamic>?;
    final languages = languagesMap?.values.map((e) => e.toString()).toList();

    return Country(
      name: json['name']?['common'] ?? 'Unknown',
      capital: (json['capital'] as List?)?.first ?? 'No capital',
      region: json['region'] ?? 'Unknown',
      flag: json['flags']?['png'] ?? '',
      population: json['population'] ?? 0,
      area: (json['area'] ?? 0).toDouble(),
      countryCode: json['cca2'] ?? '',
      currencies: currencies,
      languages: languages,
    );
  }
}
