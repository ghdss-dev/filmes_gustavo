import 'dart:typed_data';

import '../../proto/lib/src/proto/packages.pb.dart';

class RentalAdapter {
  static Rental decodeProto(Uint8List encodedRental) {

    try {

      final rental = Rental.fromBuffer(encodedRental);
      return rental;

    } catch (e) {

      throw Exception('Erro ao decodificar o proto');

    }

  }

  static Uint8List encodeRental(Rental rental) {
    
    final encodedRental = rental.writeToBuffer();
    return encodedRental;

  }
}
