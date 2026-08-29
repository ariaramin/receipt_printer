import '../models/receipt.dart';
import '../models/receipt_code.dart';
import '../models/receipt_item.dart';
import '../models/receipt_metadata.dart';
import '../models/receipt_section.dart';
import '../models/receipt_total.dart';

Receipt printerSample(String id) => switch (id) {
  'cinemaTicket' => Receipt(
    code: ReceiptCode(data: 'CH-0828-D12', type: ReceiptCodeType.barcode),
    title: 'INTERSTELLAR',
    subtitle: 'CINEMA HOUSE · 70 MM',
    sections: [
      ReceiptSection(
        title: 'EVENING SCREENING',
        rows: const [
          ReceiptMetadata(label: 'SCREEN', value: '05'),
          ReceiptMetadata(label: 'ROW / SEAT', value: 'D / 12'),
          ReceiptMetadata(label: 'DATE', value: '28 AUG 2026'),
          ReceiptMetadata(label: 'TIME', value: '08:30 PM'),
          ReceiptMetadata(label: 'TICKET', value: 'CH-0828-D12'),
        ],
      ),
    ],
    footer: 'ADMIT ONE',
  ),
  'discountToken' => Receipt(
    code: ReceiptCode(data: 'SAVE20'),
    title: '20% OFF',
    subtitle: 'YOUR NEXT ORDER',
    sections: [
      ReceiptSection(
        title: 'A LITTLE SOMETHING FOR YOU',
        rows: const [
          ReceiptMetadata(label: 'CODE', value: 'SAVE20'),
          ReceiptMetadata(label: 'VALID UNTIL', value: '30 SEP 2026'),
        ],
      ),
    ],
    footer: 'Good things come around.',
  ),
  'modern' => Receipt(
    title: 'form & field',
    subtitle: 'COFFEE, SLOWLY.\n24 Market Street',
    items: [
      ReceiptItem(title: 'Flat white', unitPrice: 450),
      ReceiptItem(title: 'Almond croissant', unitPrice: 375),
    ],
    totals: [ReceiptTotal(label: 'TOTAL', amount: 825, emphasized: true)],
    footer: 'Take a moment. Stay a little.',
  ),
  'kitchenOrder' => Receipt(
    title: 'ORDER #308',
    subtitle: 'DINE IN · TABLE 14\nSERVER: ALEX M.',
    items: [
      ReceiptItem(title: '2x Prime Ribeye Burger', unitPrice: 2200),
      ReceiptItem(title: '  * NO ONIONS', unitPrice: 0),
      ReceiptItem(title: '  * MEDIUM RARE', unitPrice: 0),
      ReceiptItem(title: '1x Truffle Parmesan Fries', unitPrice: 850),
      ReceiptItem(title: '1x Smoked BBQ Wings', unitPrice: 1400),
      ReceiptItem(title: '2x House Craft IPA', unitPrice: 700),
    ],
    totals: [ReceiptTotal(label: 'ITEMS COUNT', amount: 4)],
    metadata: const [
      ReceiptMetadata(label: 'STATION', value: 'HOT LINE / GRILL'),
      ReceiptMetadata(label: 'TIME IN', value: '19:42:15'),
      ReceiptMetadata(label: 'GUESTS', value: '3'),
    ],
    footer: 'RUSH · VIP TABLE',
  ),
  'mobileTerminal' => Receipt(
    code: ReceiptCode(data: 'https://receipt.io/tx/8391'),
    title: 'METRO EXPRESS',
    subtitle: 'AIRPORT SHUTTLE & RIDE\nVEHICLE #88 · DRIVER: SAM',
    items: [
      ReceiptItem(title: 'Trip Fare (Airport -> Downtown)', unitPrice: 4200),
      ReceiptItem(title: 'Toll Charge', unitPrice: 450),
      ReceiptItem(title: 'Driver Tip (20%)', unitPrice: 850),
    ],
    totals: [
      ReceiptTotal(label: 'Subtotal', amount: 4650),
      ReceiptTotal(label: 'TOTAL PAID', amount: 5500, emphasized: true),
    ],
    metadata: const [
      ReceiptMetadata(label: 'METHOD', value: 'CONTACTLESS VISA'),
      ReceiptMetadata(label: 'AUTH CODE', value: 'OK-94821'),
      ReceiptMetadata(label: 'DATE / TIME', value: '28 AUG 2026 14:15'),
    ],
    footer: 'Scan QR code for digital VAT invoice.',
  ),
  'parkingPass' => Receipt(
    code: ReceiptCode(data: 'PKG-2026-8831', type: ReceiptCodeType.barcode),
    title: 'METRO PARKING',
    subtitle: 'CITY CENTER GARAGE · LEVEL 3\nAUTOMATED ENTRY GATE 04',
    sections: [
      ReceiptSection(
        title: 'ENTRY DETAILS',
        rows: const [
          ReceiptMetadata(label: 'BARRIER', value: 'GATE-04 NORTH'),
          ReceiptMetadata(label: 'DATE', value: '28 AUG 2026'),
          ReceiptMetadata(label: 'TIME IN', value: '08:45 AM'),
          ReceiptMetadata(label: 'RATE', value: r'$3.50 / HOUR'),
          ReceiptMetadata(label: 'LOST TICKET', value: r'$45.00 FLAT'),
        ],
      ),
    ],
    footer: 'DO NOT BEND · KEEP IN VEHICLE',
  ),
  'artisanBakery' => Receipt(
    title: 'FLOUR & STONE',
    subtitle: 'ARTISAN SOURDOUGH & BAKERY\n12 Mill Road',
    items: [
      ReceiptItem(title: 'Country Sourdough (850g)', unitPrice: 850),
      ReceiptItem(
        title: 'Pain au Chocolat',
        unitPrice: 425,
        quantityMillis: 2000,
      ),
      ReceiptItem(title: 'Cardamom Cinnamon Knot', unitPrice: 380),
      ReceiptItem(title: 'Filter Batch Brew', unitPrice: 350),
    ],
    totals: [
      ReceiptTotal(label: 'Subtotal', amount: 2430),
      ReceiptTotal(label: 'TOTAL', amount: 2430, emphasized: true),
    ],
    metadata: const [
      ReceiptMetadata(label: 'BATCH', value: '#04 · 06:00 AM OVEN'),
      ReceiptMetadata(label: 'ALLERGENS', value: 'WHEAT, DAIRY'),
    ],
    footer: 'Baked fresh daily with stoneground flour.',
  ),
  'posCounter' => Receipt(
    title: 'SUPPLY & CO.',
    subtitle: 'EVERYDAY ESSENTIALS\n48 High Street',
    items: [
      ReceiptItem(title: 'Cotton tote', unitPrice: 1800),
      ReceiptItem(
        title: 'Pocket notebook',
        unitPrice: 650,
        quantityMillis: 2000,
      ),
      ReceiptItem(title: 'Black ink pen', unitPrice: 250),
    ],
    totals: [
      ReceiptTotal(label: 'Subtotal', amount: 3350),
      ReceiptTotal(label: 'TOTAL', amount: 3350, emphasized: true),
    ],
    metadata: const [
      ReceiptMetadata(label: 'REGISTER', value: '02'),
      ReceiptMetadata(label: 'PAYMENT', value: 'CARD · 4242'),
    ],
    footer: 'Keep this receipt for your records.',
  ),
  _ => Receipt(
    title: 'THE CORNER TABLE',
    subtitle: 'NEIGHBORHOOD KITCHEN\n18 Orchard Lane',
    items: [
      ReceiptItem(title: 'House breakfast', unitPrice: 1450),
      ReceiptItem(title: 'Filter coffee', unitPrice: 350, quantityMillis: 2000),
    ],
    totals: [
      ReceiptTotal(label: 'Subtotal', amount: 2150),
      ReceiptTotal(label: 'TOTAL', amount: 2150, emphasized: true),
    ],
    metadata: const [
      ReceiptMetadata(label: 'TABLE', value: '04'),
      ReceiptMetadata(label: 'ORDER', value: '#1042'),
    ],
    footer: 'Thanks for stopping by.\nSee you tomorrow.',
  ),
};
