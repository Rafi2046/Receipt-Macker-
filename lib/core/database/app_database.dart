import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';
import 'app_database.steps.dart';
import 'daos/business_profile_dao.dart';
import 'daos/client_dao.dart';
import 'daos/invoice_dao.dart';
import 'daos/item_dao.dart';
import 'daos/payment_dao.dart';
import 'daos/quote_dao.dart';
import 'daos/shopping_list_dao.dart';
import 'tables/business_profiles_table.dart';
import 'tables/clients_table.dart';
import 'tables/invoice_lines_table.dart';
import 'tables/invoice_numbering_table.dart';
import 'tables/invoices_table.dart';
import 'tables/items_table.dart';
import 'tables/payments_table.dart';
import 'tables/quote_lines_table.dart';
import 'tables/quote_numbering_table.dart';
import 'tables/quotes_table.dart';
import 'tables/receipt_numbering_table.dart';
import 'tables/shopping_list_items_table.dart';
import 'tables/shopping_lists_table.dart';

part 'app_database.g.dart';

/// The single SQLite database. Tables and DAOs are added per feature (M2+).
///
/// Every schema change: bump [schemaVersion], add a step in [migration],
/// add a migration test.
@DriftDatabase(
  tables: [
    BusinessProfilesTable,
    ClientsTable,
    ItemsTable,
    InvoicesTable,
    InvoiceLinesTable,
    InvoiceNumberingTable,
    PaymentsTable,
    ReceiptNumberingTable,
    QuotesTable,
    QuoteLinesTable,
    QuoteNumberingTable,
    ShoppingListsTable,
    ShoppingListItemsTable,
  ],
  daos: [
    BusinessProfileDao,
    ClientDao,
    ItemDao,
    InvoiceDao,
    PaymentDao,
    QuoteDao,
    ShoppingListDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file on a background isolate.
  factory AppDatabase.open() => AppDatabase(
    LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}${Platform.pathSeparator}${AppConstants.databaseFileName}',
      );
      return NativeDatabase.createInBackground(file);
    }),
  );

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.businessProfiles);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.clients);
        await m.createTable(schema.items);
      },
      from3To4: (m, schema) async {
        await m.createTable(schema.invoices);
        await m.createTable(schema.invoiceLines);
        await m.createTable(schema.invoiceNumbering);
      },
      from4To5: (m, schema) async {
        await m.addColumn(schema.invoices, schema.invoices.paidMinor);
        await m.createTable(schema.payments);
        await m.createTable(schema.receiptNumbering);
      },
      from5To6: (m, schema) async {
        await m.addColumn(schema.clients, schema.clients.addressLine2);
        await m.addColumn(schema.clients, schema.clients.shippingAddress);
        await m.addColumn(schema.clients, schema.clients.shippingAddressLine2);
        await m.addColumn(schema.clients, schema.clients.taxRegistrationName);
        await m.addColumn(schema.clients, schema.clients.taxRegistrationNumber);
        await m.addColumn(schema.clients, schema.clients.licenseNumber);
      },
      from6To7: (m, schema) async {
        await m.createTable(schema.quotes);
        await m.createTable(schema.quoteLines);
        await m.createTable(schema.quoteNumbering);
      },
      from7To8: (m, schema) async {
        await m.addColumn(schema.items, schema.items.defaultQuantityMilli);
        await m.addColumn(schema.items, schema.items.discountType);
        await m.addColumn(schema.items, schema.items.discountValue);
      },
      from8To9: (m, schema) async {
        await m.createTable(schema.shoppingLists);
        await m.createTable(schema.shoppingListItems);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
