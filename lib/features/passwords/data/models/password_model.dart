import 'package:hive/hive.dart';

part 'password_model.g.dart'; // Required for generator

@HiveType(typeId: 0)
class AccountInfo {
  @HiveField(0)
  final String username;
  
  @HiveField(1)
  final String password;

  AccountInfo({
    required this.username,
    required this.password,
  });
}

@HiveType(typeId: 1)
class PlatformItem {
  @HiveField(0)
  final String title;
  
  @HiveField(1)
  final List<AccountInfo> accounts;

  PlatformItem({
    required this.title,
    required this.accounts,
  });
}

@HiveType(typeId: 2)
class Category extends HiveObject {
  @HiveField(0)
  final String name;
  
  @HiveField(1)
  final List<PlatformItem> platforms;

  Category({
    required this.name,
    required this.platforms,
  });
}
