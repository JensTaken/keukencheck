import 'dart:io';

import 'package:keukencheck/classes/product.dart';
import 'package:keukencheck/functions/dutch_dates.dart';

Future<bool> printStickers(String employee, List<Product> products) async{
    for (var product in products) {
      for (var i = 0; i < product.quantity; i++) {
        print({product.name, DateTime.now().add(Duration(days: product.days)), product.categories, employee});
        final exitCode = await printLabel(product.name, DateTime.now().add(Duration(days: product.days)), employee);
        if (exitCode != 0) {
          return false;
        }
      }
    }
    
    return true;
}

Future<int> printLabel(String naam, DateTime wegOpDatum, String medewerker) async {
    final String formattedDate = formatDutchDate(wegOpDatum);
    final String wegOpTekst = "Weg op:";
    try {
      final result = await Process.run(
      r'C:\Users\Horeko\AppData\Local\Programs\Python\Python313\python.exe',
      [
        r'C:\Program Files\Keukencheck\print.py',
        naam,
        formattedDate,
        wegOpTekst,
        medewerker
      ],
      );
      return result.exitCode;
    } catch (e) {
      return 404;
    }
  }