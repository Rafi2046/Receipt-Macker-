import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_maker/core/utils/initials.dart';

void main() {
  test('Latin names', () {
    expect(Initials.of('Rahim Uddin'), 'RU');
    expect(Initials.of('  rahim   uddin  khan '), 'RU');
    expect(Initials.of('Madonna'), 'M');
    expect(Initials.of(''), '');
  });

  test('Bangla names keep whole letters and conjuncts', () {
    expect(Initials.of('রহিম উদ্দিন'), 'রউ');
    expect(Initials.of('ক্ষমা রায়'), 'ক্ষর');
    expect(Initials.of('শ্রাবন্তী'), 'শ্র');
  });

  test('Bangla initials drop vowel signs and marks', () {
    expect(Initials.of('ক্লায়েন্ট নেই'), 'ক্লন');
    expect(Initials.of('কৌশিক চাঁদ'), 'কচ');
    expect(Initials.of('সুমি'), 'স');
    expect(Initials.of('ড়ুবি'), 'ড়');
  });

  test('a word that is only a mark keeps it rather than going blank', () {
    expect(Initials.of('া'), 'া');
  });
}
