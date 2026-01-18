import '../entities/entry.dart';

abstract class EntryRepository {
  Future<List<Entry>> getEntriesByAccountId(String accountId);
  Future<void> addEntry(Entry entry);
  Future<void> updateEntry(Entry entry);
  Future<void> deleteEntry(String id);
}
