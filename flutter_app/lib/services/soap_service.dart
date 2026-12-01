import 'package:http/http.dart' as http;
import '../config.dart';
import 'api_client.dart';

class SoapStats {
  final double noteMoyenne;
  final int avoir;
  final int encours;
  final int vu;
  final String niveau;
  const SoapStats(this.noteMoyenne, this.avoir, this.encours, this.vu, this.niveau);
}

/// Consomme le service SOAP StatistiquesFilms par requête HTTP POST
/// contenant une enveloppe SOAP (sans bibliothèque supplémentaire).
class SoapService {
  static const _ns = 'http://soa.cinetrack.iset.tn/';

  static String _envelope(String operation, int userId) => '''<?xml version="1.0" encoding="UTF-8"?>
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:soa="$_ns">
  <soapenv:Header/>
  <soapenv:Body>
    <soa:$operation>
      <idUtilisateur>$userId</idUtilisateur>
    </soa:$operation>
  </soapenv:Body>
</soapenv:Envelope>''';

  static Future<String> _call(String operation, int userId) async {
    final http.Response r;
    try {
      r = await http
          .post(
            Uri.parse(soapUrl),
            headers: {
              'Content-Type': 'text/xml; charset=utf-8',
              'SOAPAction': '""',
            },
            body: _envelope(operation, userId),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw ApiException(0, 'Service SOAP injoignable');
    }
    if (r.statusCode != 200) {
      throw ApiException(r.statusCode, 'Le service SOAP a renvoyé une erreur');
    }
    return r.body;
  }

  static String? _tag(String xml, String tag) =>
      RegExp('<(?:\\w+:)?$tag>([^<]*)</(?:\\w+:)?$tag>').firstMatch(xml)?.group(1);

  /// Appelle les trois opérations pour l'utilisateur connecté.
  static Future<SoapStats> fetch() async {
    final userId = await ApiClient.userId();
    if (userId == null) throw ApiException(401, 'Utilisateur inconnu');

    final moyenne = await _call('noteMoyenne', userId);
    final repartition = await _call('repartitionParStatut', userId);
    final niveau = await _call('niveauCinephile', userId);

    int count(String t) => int.tryParse(_tag(repartition, t) ?? '') ?? 0;
    return SoapStats(
      double.tryParse(_tag(moyenne, 'return') ?? '') ?? 0,
      count('avoir'),
      count('encours'),
      count('vu'),
      _tag(niveau, 'return') ?? '',
    );
  }
}
