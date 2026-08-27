import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';
import 'package:http/http.dart' as http;
import 'package:filmes_gustavo/src/external/adapters/rental_adapter.dart';


class RentalDatasource {

  final client = http.Client();

  Future<bool> rentalMovie(Rental rental) async {

    try {

      final response = await client.post(

        Uri.parse('http://127.0.0.1:8000/rental'),
        body: RentalAdapter.encodeRental(rental),

      );

      return response.statusCode == 200;

    } catch(e) {

      throw Exception('Erro ao conectar ao servidor');
    }
  }

  Future<bool> watchMovie(Rental rental) async {

    try {

      final response = await client.post(

        Uri.parse('http://127.0.0.1:8000/watch'),
        body: RentalAdapter.encodeRental(rental),
      );

      return response.statusCode == 200;

    } catch (e) {

      throw Exception('Erro ao conectar ao servidor');
    }
  }
}
