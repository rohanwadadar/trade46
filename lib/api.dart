// lib/services/alpha_vantage_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class AlphaVantageService {
  static const String _apiKey = 'CF7H37OIS5NWDTN3';

  Future<Map<String, dynamic>> fetchOverview(String symbol) async {
    final Uri url = Uri.parse(
      'https://www.alphavantage.co/query?function=OVERVIEW&symbol=$symbol&apikey=$_apiKey',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to fetch overview');
    }
  }

  Future<Map<String, dynamic>> fetchBalanceSheet(String symbol) async {
    final Uri url = Uri.parse(
      'https://www.alphavantage.co/query?function=BALANCE_SHEET&symbol=$symbol&apikey=$_apiKey',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to fetch balance sheet');
    }
  }

  Future<Map<String, dynamic>> fetchCashFlow(String symbol) async {
    final Uri url = Uri.parse(
      'https://www.alphavantage.co/query?function=CASH_FLOW&symbol=$symbol&apikey=$_apiKey',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to fetch cash flow');
    }
  }

  Future<Map<String, dynamic>> fetchEarnings(String symbol) async {
    final Uri url = Uri.parse(
      'https://www.alphavantage.co/query?function=EARNINGS&symbol=$symbol&apikey=$_apiKey',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Failed to fetch earnings');
    }
  }
}
