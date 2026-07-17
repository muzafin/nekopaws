import 'package:flutter_riverpod/flutter_riverpod.dart';

// Dummy Cat Fact Service for Tahap 2
class CatFactModel {
  final String fact;
  CatFactModel({required this.fact});
}

class CatFactService {
  Future<CatFactModel> fetchFact() async {
    return CatFactModel(fact: "Kucing tidur 12-16 jam sehari!");
  }
}

final catFactProvider = FutureProvider.autoDispose<CatFactModel>((ref) async {
  return CatFactService().fetchFact();
});
