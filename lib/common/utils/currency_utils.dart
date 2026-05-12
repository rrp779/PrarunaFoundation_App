import 'package:intl/intl.dart';
import 'package:prarunafoundation_new_app/app/models/currency_model.dart';
import 'package:prarunafoundation_new_app/app/services/guest_service/guest_service.dart';
import 'package:prarunafoundation_new_app/common/data/api_public_data.dart';
import 'package:prarunafoundation_new_app/common/data/app_data.dart';

class CurrencyUtils{

  static late String userCurrency;
  
  CurrencyUtils(){
    AppData.getCurrency().then((value) {
      userCurrency = value;
      GuestService.getCurrencyList();
    });
  }
  

  init(){
    AppData.getCurrency().then((value) {
      userCurrency = value;
    });
  }

  static String getSymbol(String currency){
    var format = NumberFormat.simpleCurrency(name: currency);

    return format.currencySymbol;
  }
  

  static String calculator(var price) {
    String? symbol;
    
    print(PublicData.apiConfigData?['currency_position']);
    
    // multi_currency is off
    if(PublicData.apiConfigData?['multi_currency'] == false){
      symbol = getSymbol(PublicData.apiConfigData?['currency']['name']);
    }

    symbol ??= getSymbol(userCurrency);

    
    if(PublicData.currencyListData.indexWhere((element) => element.currency == userCurrency) == -1){
      return PublicData.apiConfigData?['currency_position']?.toString().toLowerCase() == 'right' ? '$price$symbol' : '$symbol$price';
    }

    CurrencyModel currency =  PublicData.currencyListData[PublicData.currencyListData.indexWhere((element) => element.currency == userCurrency)];
    final rate = (currency.exchangeRate == null || (currency.exchangeRate ?? 0) <= 0)
        ? 1.0
        : (currency.exchangeRate as num).toDouble();
    double newPrice = (price ?? 0.0) * rate;

    switch (currency.currencyPosition) {
      case 'right':
        return '${newPrice.toStringAsFixed(currency.currencyDecimal ?? 0)}$symbol';
        
      case 'right_with_space':
        return '${newPrice.toStringAsFixed(currency.currencyDecimal ?? 0)} $symbol';
      
      case 'left':
        return '$symbol${newPrice.toStringAsFixed(currency.currencyDecimal ?? 0)}';

      case 'left_with_space':
        return '$symbol ${newPrice.toStringAsFixed(currency.currencyDecimal ?? 0)}';
        
      default:
        return ' ';    
    }

    
  }
}