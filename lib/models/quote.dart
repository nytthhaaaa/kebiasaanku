class Quote {
  final String isi;
  final String penulis;

  const Quote({required this.isi, required this.penulis});

  factory Quote.fromJson(Map<String, dynamic> j) =>
      Quote(isi: j['quote'] ?? '', penulis: j['author'] ?? '');

  Map<String, dynamic> toJson() => {'quote': isi, 'author': penulis};
}
