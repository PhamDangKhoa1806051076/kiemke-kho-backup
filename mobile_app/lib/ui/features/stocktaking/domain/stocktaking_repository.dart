import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

/// Abstraction for stocktaking data access (Dependency Inversion Principle).
abstract interface class StocktakingRepository {
  List<StocktakingSession> getSessions();

  List<OfflineSyncRecord> getSyncRecords();

  Future<List<OfflineSyncRecord>> syncPendingRecords(
    List<OfflineSyncRecord> current,
  );

  ChatBubbleData buildChatbotReply(String prompt);
}
