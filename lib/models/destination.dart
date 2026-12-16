// Lab 3 (fromJson) + Lab 4 (toMap / fromMap)
class Destination {
  final String name;
  final String capital;
  final String region;
  final int population;
  final String flagUrl;

  Destination({
    required this.name,
    required this.capital,
    required this.region,
    required this.population,
    required this.flagUrl,
  });

  // Lab 3 - from the API
  factory Destination.fromJson(Map<String, dynamic> json) {
    final capital = json['capital'];
    final code = json['alpha2Code'].toString().toLowerCase();
    return Destination(
      name: json['name'],
      capital: (capital == null || capital == '') ? 'N/A' : capital,
      region: json['region'],
      population: json['population'],
      flagUrl: 'https://flagcdn.com/w80/$code.png',
    );
  }

  // Lab 4 Task 4.1 - to / from a SQLite row
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'capital': capital,
      'region': region,
      'population': population,
      'flagUrl': flagUrl,
    };
  }

  factory Destination.fromMap(Map<String, dynamic> map) {
    return Destination(
      name: map['name'],
      capital: map['capital'],
      region: map['region'],
      population: map['population'],
      flagUrl: map['flagUrl'],
    );
  }
}
