import '../../invoices/domain/models/invoice_stage.dart';

/// Debug builds only: realistic, tidy data for store screenshots and
/// onboarding art. Prices are BDT minor units (poisha).
abstract final class ShowcaseData {
  static const businessName = 'Nexa Creative Studio';

  static const clients = <ShowcaseClient>[
    ShowcaseClient(
      'Acme Solutions Ltd.',
      '+880 1711-202020',
      'accounts@acme.example.com',
      'Gulshan 2, Dhaka',
    ),
    ShowcaseClient(
      'Bright Marketing',
      '+880 1819-454545',
      'hello@bright.example.com',
      'Banani, Dhaka',
    ),
    ShowcaseClient(
      'Green Leaf Café',
      '+880 1552-787878',
      'owner@greenleaf.example.com',
      'Dhanmondi 27, Dhaka',
    ),
    ShowcaseClient(
      'Studio Pixel',
      '+880 1912-121212',
      'team@studiopixel.example.com',
      'Agrabad, Chattogram',
    ),
    ShowcaseClient(
      'Rahman Traders',
      '+880 1611-333444',
      'rahman.traders@example.com',
      'Zindabazar, Sylhet',
    ),
  ];

  static const items = <ShowcaseItem>[
    ShowcaseItem(
      'Logo design',
      'Three concepts, two revisions',
      'package',
      1500000,
    ),
    ShowcaseItem(
      'Website design',
      'Up to 5 pages, responsive',
      'package',
      4500000,
    ),
    ShowcaseItem(
      'Social media post',
      'Designed for Facebook & Instagram',
      'post',
      150000,
    ),
    ShowcaseItem(
      'Product photography',
      'Edited, high resolution',
      'photo',
      80000,
    ),
    ShowcaseItem(
      'Monthly maintenance',
      'Updates, backups, support',
      'month',
      800000,
    ),
    ShowcaseItem('Business cards', 'Printed, 500 pcs', 'box', 120000),
  ];

  /// Newest first. [issuedDaysAgo] and [dueInDays] are from today.
  static const invoices = <ShowcaseInvoice>[
    ShowcaseInvoice(
      client: 0,
      issuedDaysAgo: 1,
      dueInDays: 14,
      lines: [(1, 1000), (4, 1000)],
      paidPercent: 100,
    ),
    ShowcaseInvoice(
      client: 1,
      issuedDaysAgo: 3,
      dueInDays: 12,
      lines: [(2, 6000), (3, 5000)],
      paidPercent: 50,
    ),
    ShowcaseInvoice(
      client: 2,
      issuedDaysAgo: 4,
      dueInDays: 11,
      lines: [(0, 1000), (5, 2000)],
    ),
    ShowcaseInvoice(
      client: 3,
      issuedDaysAgo: 6,
      dueInDays: 1,
      lines: [(2, 4000)],
      stage: InvoiceStage.draft,
    ),
    ShowcaseInvoice(
      client: 4,
      issuedDaysAgo: 25,
      dueInDays: -10,
      lines: [(3, 12000), (5, 1000)],
    ),
    ShowcaseInvoice(
      client: 0,
      issuedDaysAgo: 9,
      dueInDays: 6,
      lines: [(4, 1000), (2, 8000)],
      paidPercent: 100,
    ),
    ShowcaseInvoice(
      client: 1,
      issuedDaysAgo: 12,
      dueInDays: 3,
      lines: [(0, 1000)],
      paidPercent: 100,
    ),
  ];
}

class ShowcaseClient {
  const ShowcaseClient(this.name, this.phone, this.email, this.address);
  final String name, phone, email, address;
}

class ShowcaseItem {
  const ShowcaseItem(this.name, this.description, this.unit, this.priceMinor);
  final String name, description, unit;
  final int priceMinor;
}

class ShowcaseInvoice {
  const ShowcaseInvoice({
    required this.client,
    required this.issuedDaysAgo,
    required this.dueInDays,
    required this.lines,
    this.stage = InvoiceStage.sent,
    this.paidPercent = 0,
  });

  final int client, issuedDaysAgo, dueInDays, paidPercent;

  /// (item index, quantity in thousandths).
  final List<(int, int)> lines;
  final InvoiceStage stage;
}
