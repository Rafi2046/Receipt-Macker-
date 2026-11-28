import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/database/app_database_provider.dart';
import '../../core/services/clock.dart';
import 'data/repositories/shopping_list_repository_impl.dart';
import 'domain/repositories/shopping_list_repository.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
ShoppingListRepository shoppingListRepository(Ref ref) =>
    ShoppingListRepositoryImpl(
      ref.watch(appDatabaseProvider).shoppingListDao,
      now: ref.watch(clockProvider),
    );
