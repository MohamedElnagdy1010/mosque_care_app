import '../entities/mosque.dart';

abstract class MosqueRepository {
  Future<List<Mosque>> getMosques();

  Future<Mosque?> getMosqueById(String mosqueId);
}
