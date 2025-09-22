import 'package:realm/realm.dart';
import 'item_repository.dart';
import 'item_repository_impl.dart' as item_impl;
import 'ocr_service.dart';
import 'image_recognition_service.dart';
import 'notification_service.dart';
import 'migration_service.dart';

class ServiceFactory {
  static late OCRService ocrService;
  static late ImageRecognitionService imageRecog;
  static late NotificationService notifier;

  static void initDefault(){
    ocrService = TesseractService();
    imageRecog = TfliteImageRecognitionService();
    notifier = NotificationService();
  }
}

// Factory helper to create repositories
class RepositoryFactory {
  static late ItemRepository itemRepo;
  static void initRealm(Realm realm) {
    itemRepo = item_impl.RealmItemRepository(realm);
  }
}