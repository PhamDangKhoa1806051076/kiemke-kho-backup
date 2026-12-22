import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/ui/features/stocktaking/controllers/stocktaking_controller.dart';
import 'package:stocktaking_app/ui/features/stocktaking/data/in_memory_stocktaking_repository.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

void main() {
  test('StocktakingController caches session buckets and updates scan counts', () {
    final StocktakingController controller = StocktakingController(
      repository: const InMemoryStocktakingRepository(syncDelay: Duration.zero),
    );
    addTearDown(controller.dispose);

    expect(controller.sessionsForPhase(SessionPhase.active).length, 2);
    expect(controller.sessionsForPhase(SessionPhase.upcoming).length, 1);
    expect(controller.sessionsForPhase(SessionPhase.submitted).length, 1);

    controller.toggleOnline();
    expect(controller.isOnline, isFalse);

    controller.resolveDuplicateAccumulate(12);
    expect(controller.lastScannedQty, 36);
    expect(controller.pendingSyncBadgeCount, 13);

    controller.resolveDuplicateReplace(10);
    expect(controller.lastScannedQty, 10);
    expect(controller.pendingSyncBadgeCount, 14);
  });

  test('StocktakingController syncs offline queue and handles chatbot prompts', () async {
    final StocktakingController controller = StocktakingController(
      repository: const InMemoryStocktakingRepository(syncDelay: Duration.zero),
    );
    addTearDown(controller.dispose);

    expect(controller.unsyncedRecordCount, 3);
    await controller.syncNow();
    expect(controller.unsyncedRecordCount, 0);
    expect(controller.isOnline, isTrue);
    expect(controller.pendingSyncBadgeCount, 0);

    final int initialMessages = controller.chatMessages.length;
    controller.sendChatPrompt('   ');
    expect(controller.chatMessages.length, initialMessages);

    controller.sendChatPrompt('Hàng bị lỗi/hỏng?');
    expect(controller.chatMessages.length, initialMessages + 2);
    expect(
      controller.chatMessages.last.sourceCitation,
      'Nguồn: SOP-KK-03, mục 5.1',
    );
  });

  test('StocktakingController safely ignores notifications after dispose', () async {
    final StocktakingController controller = StocktakingController(
      repository: const InMemoryStocktakingRepository(
        syncDelay: Duration(milliseconds: 20),
      ),
    );

    final Future<void> pending = controller.syncNow();
    controller.dispose();
    await pending;
    controller.toggleOnline();
  });
}
