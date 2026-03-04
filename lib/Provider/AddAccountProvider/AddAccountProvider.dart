import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../Utils/Constant/AssetImages.dart';
import '../../Utils/Constant/KeysConstant.dart';
import '../../Utils/HelperFunction/SqliteHelperFunction.dart';

class AddAccountProvider extends ChangeNotifier {
  List<Map<String, dynamic>> addAccountBottomSheetDataList = [
    {
      "title": "Account name",
      "detailTitle": "Savings",
      "image": AssetsImages.accountIcon,
    },
    {
      "title": "Current balance",
      "detailTitle": "0.00",
      "image": AssetsImages.calculatorIcon,
    },
    {
      "title": "Currency",
      "detailTitle": "Dinar",
      "image": AssetsImages.currencyIcon,
    },
    {
      "title": "Type",
      "detailTitle": "Cash",
      "image": AssetsImages.currencyTypeIcon,
    },
    {
      "title": "Color",
      "detailTitle": "",
      "image": "",
    },
  ];

  Color? selectedColor;

  void updateDetailTitle(int index, String newTitle) {
    if (index >= 0 && index < addAccountBottomSheetDataList.length) {
      addAccountBottomSheetDataList[index]['detailTitle'] = newTitle;
      notifyListeners();
    } else {}
  }

  void updateSelectedColor(Color color) {
    selectedColor = color;
    addAccountBottomSheetDataList[4]['image'] = selectedColor;
    notifyListeners();
  }

  Future<void> saveDataToDatabase() async {
    try {
      String uniqueId = Uuid().v4();

      final accountData = {
        'id': uniqueId,
        'data': jsonEncode({
          "accountName": addAccountBottomSheetDataList[0]['detailTitle'],
          "currentBalance": addAccountBottomSheetDataList[1]['detailTitle'],
          "currency": addAccountBottomSheetDataList[2]['detailTitle'],
          "type": addAccountBottomSheetDataList[3]['detailTitle'],
          "color":
              selectedColor != null ? selectedColor?.value.toRadixString(16).padLeft(8, '0').substring(2) : "FFFFFFFF",
        }),
      };

      await SqliteHelperFunction().addData(
        dataBaseKey: KeysConstant.addAccount,
        bodyData: accountData,
      );
    } catch (e) {}
  }

  Future<void> loadDataFromDatabase() async {
    try {
      final List<Map<String, dynamic>> fetchedData =
          await SqliteHelperFunction().getData(dataBaseKey: KeysConstant.addAccount);
      if (fetchedData.isNotEmpty) {
        final Map<String, dynamic> latestData = jsonDecode(fetchedData.last['data']);
        addAccountBottomSheetDataList[0]['detailTitle'] = latestData['accountName'] ?? "Savings";
        addAccountBottomSheetDataList[1]['detailTitle'] = latestData['currentBalance'] ?? "0.00";
        addAccountBottomSheetDataList[2]['detailTitle'] = latestData['currency'] ?? "Dinar";
        addAccountBottomSheetDataList[3]['detailTitle'] = latestData['type'] ?? "Cash";
        selectedColor = Color(int.parse(latestData['color'] ?? "FFFFFFFF", radix: 16));
        // Use the ID as needed, if you're storing it in the UI
        String accountId = fetchedData.last['id'];
        notifyListeners();
      } else {}
    } catch (e) {}
  }

  Future<void> removeAccountById(int accountId) async {
    try {
      await SqliteHelperFunction().deleteData(
        dataBaseKey: KeysConstant.addAccount,
        id: accountId,
      );
    } catch (e) {}
  }
}
