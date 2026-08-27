

import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';

class RentalData {

  final Rental rental;

  RentalData(this.rental);

  int get userId => rental.userId;
  int get movieId => rental.movieId;

}