import '../../../core/utils/calendar_date.dart';
import '../../../core/utils/id_generator.dart';
import '../../business_profile/business_profile.dart';
import '../../clients/clients.dart';
import '../../invoices/domain/logic/invoice_calculator.dart';
import '../../invoices/domain/models/bill_to.dart';
import '../../invoices/domain/models/invoice.dart';
import '../../invoices/domain/models/line_item.dart';
import '../../invoices/domain/repositories/invoice_repository.dart';
import '../../items/domain/repositories/item_repository.dart';
import '../../items/items.dart';
import '../../payments/payments.dart';
import 'showcase_data.dart';

/// Debug builds only: fills the app with [ShowcaseData] so every screen
/// looks real in screenshots. Keeps an existing business profile.
class ShowcaseSeeder {
  ShowcaseSeeder({
    required this.profiles,
    required this.clients,
    required this.items,
    required this.invoices,
    required this.payments,
  });

  final BusinessProfileRepository profiles;
  final ClientRepository clients;
  final ItemRepository items;
  final InvoiceRepository invoices;
  final PaymentRepository payments;

  static const _currency = 'BDT';

  Future<void> seed(DateTime now) async {
    await _ensureProfile(now);
    final savedClients = [
      for (final c in ShowcaseData.clients) await _saveClient(c, now),
    ];
    for (final i in ShowcaseData.items) {
      await items.save(
        Item(
          id: IdGenerator.next(),
          name: i.name,
          description: i.description,
          unit: i.unit,
          unitPriceMinor: i.priceMinor,
          currencyCode: _currency,
          createdAt: now,
          updatedAt: now,
        ),
      );
    }
    final today = CalendarDate.fromLocal(now);
    // Oldest first, so the newest invoice gets the highest number.
    for (final spec in ShowcaseData.invoices.reversed) {
      await _saveInvoice(spec, savedClients[spec.client], today, now);
    }
  }

  Future<void> _ensureProfile(DateTime now) async {
    final existing = (await profiles.load()).valueOrNull;
    if (existing != null) return;
    await profiles.save(
      BusinessProfile(
        id: IdGenerator.next(),
        name: ShowcaseData.businessName,
        address: 'House 18, Road 11, Banani, Dhaka 1213',
        phone: '+880 1700-112233',
        email: 'hello@nexastudio.example.com',
        paymentInstructions: 'bKash: 01700-112233\nCity Bank A/C 1234 5678 90',
        defaultNotes: 'Thank you for your business!',
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<Client> _saveClient(ShowcaseClient c, DateTime now) async {
    final client = Client(
      id: IdGenerator.next(),
      name: c.name,
      phone: c.phone,
      email: c.email,
      address: c.address,
      createdAt: now,
      updatedAt: now,
    );
    await clients.save(client);
    return client;
  }

  Future<void> _saveInvoice(
    ShowcaseInvoice spec,
    Client client,
    CalendarDate today,
    DateTime now,
  ) async {
    final number = (await invoices.suggestNumber()).valueOrNull ?? 'X';
    final issued = today.addDays(-spec.issuedDaysAgo);
    final invoice = Invoice(
      id: IdGenerator.next(),
      number: number,
      currencyCode: _currency,
      issueDate: issued,
      dueDate: today.addDays(spec.dueInDays),
      stage: spec.stage,
      createdAt: now,
      updatedAt: now,
      clientId: client.id,
      billTo: BillTo(
        name: client.name,
        phone: client.phone,
        email: client.email,
        address: client.address,
      ),
      lines: [
        for (final (index, qty) in spec.lines)
          LineItem(
            id: IdGenerator.next(),
            name: ShowcaseData.items[index].name,
            description: ShowcaseData.items[index].description,
            unit: ShowcaseData.items[index].unit,
            quantityMilli: qty,
            unitPriceMinor: ShowcaseData.items[index].priceMinor,
          ),
      ],
      notes: 'Thank you for your business!',
      paymentInstructions: 'bKash: 01700-112233',
    );
    final saved = (await invoices.save(invoice)).valueOrNull;
    if (saved == null || spec.paidPercent == 0) return;
    final total = InvoiceCalculator.calculate(saved).total;
    await payments.save(
      Payment(
        id: IdGenerator.next(),
        invoiceId: saved.id,
        amountMinor: total * spec.paidPercent ~/ 100,
        paidOn: issued.addDays(1),
        method: spec.paidPercent == 100
            ? PaymentMethod.bankTransfer
            : PaymentMethod.bkash,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }
}
