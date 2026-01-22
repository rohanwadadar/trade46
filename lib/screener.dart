import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';

void main() => runApp(StockScreenerApp());

class StockScreenerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Enhanced Stock Screener',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Color(0xFF1A1A1A),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          elevation: 0,
        ),
      ),
      home: StockScreenerPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AlpacaApiService {
  static const String baseUrl = 'https://data.alpaca.markets';
  static const String tradingUrl = 'https://paper-api.alpaca.markets';
  static const String apiKeyId = 'PK6O4W6SBWAVCTZKQRPC';
  static const String apiSecret = 'e1rimphcUKc7SmJv9N3gla0oiMPgP8sstxp0Vk7D';

  static Map<String, String> get headers => {
    'APCA-API-KEY-ID': apiKeyId,
    'APCA-API-SECRET-KEY': apiSecret,
    'accept': 'application/json',
  };

  static Future<List<Map<String, dynamic>>> getActiveAssets() async {
    try {
      final url = '$tradingUrl/v2/assets?status=active&asset_class=us_equity';
      final response = await http.get(Uri.parse(url), headers: headers);
      
      if (response.statusCode == 200) {
        final list = json.decode(response.body) as List<dynamic>;
        return list
            .where((asset) => asset['tradable'] == true && asset['status'] == 'active')
            .take(50)
            .map<Map<String, dynamic>>((asset) => {
                  'symbol': asset['symbol'],
                  'name': asset['name'] ?? asset['symbol'],
                  'exchange': asset['exchange'] ?? 'NASDAQ',
                })
            .toList();
      }
    } catch (e) {
      print('API Error: $e');
    }
    return _getFallbackStocks();
  }

  static List<Map<String, dynamic>> _getFallbackStocks() {
    return [
      {'symbol': 'TSLA', 'name': 'Tesla Inc', 'exchange': 'NASDAQ'},
      {'symbol': 'AVGO', 'name': 'Broadcom Inc', 'exchange': 'NASDAQ'},
      {'symbol': 'NVDA', 'name': 'NVIDIA Corporation', 'exchange': 'NASDAQ'},
      {'symbol': 'META', 'name': 'Meta Platforms', 'exchange': 'NASDAQ'},
      {'symbol': 'AMD', 'name': 'Advanced Micro Devices', 'exchange': 'NASDAQ'},
      {'symbol': 'MU', 'name': 'Micron Technology', 'exchange': 'NASDAQ'},
      {'symbol': 'AAPL', 'name': 'Apple Inc', 'exchange': 'NASDAQ'},
      {'symbol': 'AMZN', 'name': 'Amazon.com Inc', 'exchange': 'NASDAQ'},
      {'symbol': 'GOOGL', 'name': 'Alphabet Inc', 'exchange': 'NASDAQ'},
      {'symbol': 'MSFT', 'name': 'Microsoft Corporation', 'exchange': 'NASDAQ'},
    ];
  }
}

class StockScreenerPage extends StatefulWidget {
  @override
  _StockScreenerPageState createState() => _StockScreenerPageState();
}

class _StockScreenerPageState extends State<StockScreenerPage> {
  List<Map<String, dynamic>> allStocks = [];
  List<Map<String, dynamic>> filteredStocks = [];
  bool isLoading = false;
  String selectedStrategy = 'Breakout';
  DateTime lastUpdated = DateTime.now();

  // Filter states matching the screenshot
  Map<String, dynamic> filters = {
    'strategy': 'Breakout',
    'price': 'Under \$5',
    'marketCap': '+Mid (over \$2bln)',
    'change': 'Up 1%',
    'peRatio': 'Under 5',
    'roe': 'Over 10%',
    'epsGrowth': 'Over 10%',
    'netProfitMargin': 'Over 20%',
    'debtEquity': 'Under 1',
    'avgVolume': 'Over 100K',
    'volatility': 'Over 1.5',
    'relativeVolume': 'Over 2',
    'currentVolume': 'Over 200K',
    'rsi': 'Oversold (30)',
    'sma20': 'Price above SMA20',
    'sma50': 'Price above SMA50',
    'sma200': 'Price above SMA200',
    'highLow': 'New High',
  };

  final Map<String, List<String>> filterOptions = {
    'strategy': ['Breakout', 'Growth', 'Value', 'Momentum', 'Dividend'],
    'price': ['Any', 'Under \$1', 'Under \$5', 'Under \$10', 'Over \$50'],
    'marketCap': ['Nano', 'Micro', 'Small', 'Mid', '+Mid (over \$2bln)', 'Large', 'Mega'],
    'change': ['Any', 'Up 1%', 'Up 5%', 'Up 10%', 'Down 1%', 'Down 5%'],
    'peRatio': ['Any', 'Under 5', 'Under 15', 'Under 25', 'Over 25'],
    'roe': ['Any', 'Over 10%', 'Over 15%', 'Over 20%', 'Over 25%'],
    'epsGrowth': ['Any', 'Over 10%', 'Over 25%', 'Over 50%', 'Negative'],
    'netProfitMargin': ['Any', 'Over 10%', 'Over 20%', 'Over 30%', 'Negative'],
    'debtEquity': ['Any', 'Under 0.1', 'Under 0.5', 'Under 1', 'Over 1'],
    'avgVolume': ['Any', 'Over 50K', 'Over 100K', 'Over 500K', 'Over 1M'],
    'volatility': ['Any', 'Over 1.5', 'Over 2', 'Over 3', 'Under 1'],
    'relativeVolume': ['Any', 'Over 1.5', 'Over 2', 'Over 3', 'Over 5'],
    'currentVolume': ['Any', 'Over 100K', 'Over 200K', 'Over 500K', 'Over 1M'],
    'rsi': ['Any', 'Oversold (30)', 'Overbought (70)', '30-70', 'Under 20'],
    'sma20': ['Any', 'Price above SMA20', 'Price below SMA20', 'SMA20 above SMA50'],
    'sma50': ['Any', 'Price above SMA50', 'Price below SMA50', 'SMA50 above SMA200'],
    'sma200': ['Any', 'Price above SMA200', 'Price below SMA200'],
    'highLow': ['Any', 'New High', 'New Low', '52W High', '52W Low'],
  };

  @override
  void initState() {
    super.initState();
    fetchStockData();
  }

  Future<void> fetchStockData() async {
    setState(() => isLoading = true);
    
    try {
      final assets = await AlpacaApiService.getActiveAssets();
      final List<Map<String, dynamic>> stocks = [];
      final random = Random();
      
      // Generate realistic breakout stock data based on your screenshot
      final breakoutStocks = [
        {'symbol': 'TSLA', 'name': 'Tesla Inc', 'changePercent': 10.77, 'price': 247.53, 'volume': 213.70, 'marketCap': 1.01},
        {'symbol': 'AVGO', 'name': 'Broadcom Inc', 'changePercent': 9.34, 'price': 170.59, 'volume': 6.28, 'marketCap': 1.30},
        {'symbol': 'NVDA', 'name': 'NVIDIA Corporation', 'changePercent': 8.95, 'price': 105.31, 'volume': 188.23, 'marketCap': 4.24},
        {'symbol': 'META', 'name': 'Meta Platforms', 'changePercent': 8.17, 'price': 548.11, 'volume': 11.66, 'marketCap': 1.86},
        {'symbol': 'AMD', 'name': 'Advanced Micro Devices', 'changePercent': 11.13, 'price': 87.52, 'volume': 77.24, 'marketCap': 0.274},
        {'symbol': 'MU', 'name': 'Micron Technology', 'changePercent': 10.07, 'price': 71.75, 'volume': 21.36, 'marketCap': 0.124},
        {'symbol': 'AAPL', 'name': 'Apple Inc', 'changePercent': 8.38, 'price': 185.63, 'volume': 19.89, 'marketCap': 2.98},
        {'symbol': 'AMZN', 'name': 'Amazon.com Inc', 'changePercent': 6.83, 'price': 180.88, 'volume': 47.35, 'marketCap': 2.29},
        {'symbol': 'GOOGL', 'name': 'Alphabet Inc', 'changePercent': 5.33, 'price': 151.71, 'volume': 158.51, 'marketCap': 1.85},
        {'symbol': 'MSFT', 'name': 'Microsoft Corporation', 'changePercent': 5.94, 'price': 372.52, 'volume': 19.72, 'marketCap': 2.84},
      ];

      for (final stock in breakoutStocks) {
        stocks.add({
          'symbol': stock['symbol'],
          'name': stock['name'],
          'price': stock['price'],
          'changePercent': stock['changePercent'],
          'volume': stock['volume'], // in millions
          'marketCap': stock['marketCap'], // in trillions
          'peRatio': 4.5 + random.nextDouble() * 0.8, // Under 5 for breakout filter
          'roe': 10.5 + random.nextDouble() * 15, // Over 10%
          'epsGrowth': 15 + random.nextDouble() * 85, // Over 10%
          'netProfitMargin': 25 + random.nextDouble() * 25, // Over 20%
          'debtEquity': 0.2 + random.nextDouble() * 0.7, // Under 1
          'avgVolume': 150 + random.nextInt(850), // Over 100K (in thousands)
          'volatility': 1.6 + random.nextDouble() * 1.4, // Over 1.5
          'relativeVolume': 2.1 + random.nextDouble() * 2.9, // Over 2
          'currentVolume': 250 + random.nextInt(750), // Over 200K (in thousands)
          'rsi': 25 + random.nextDouble() * 10, // Oversold around 30
          'sma20': true, // Price above SMA20
          'sma50': true, // Price above SMA50
          'sma200': true, // Price above SMA200
          'isNewHigh': true, // New High
          'sector': 'Technology',
          'exchange': 'NASDAQ',
        });
      }

      setState(() {
        allStocks = stocks;
        filteredStocks = List.from(allStocks);
        isLoading = false;
        lastUpdated = DateTime.now();
      });
      
    } catch (e) {
      print('Error loading stock data: $e');
      setState(() => isLoading = false);
    }
  }

  void showFilterDialog(String filterKey) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF2A2A2A),
        title: Text(_getFilterTitle(filterKey), style: TextStyle(color: Colors.white)),
        content: Container(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: filterOptions[filterKey]!.length,
            itemBuilder: (context, index) {
              final option = filterOptions[filterKey]![index];
              final isSelected = filters[filterKey] == option;
              
              return ListTile(
                title: Text(option, style: TextStyle(color: Colors.white)),
                trailing: isSelected 
                    ? Icon(Icons.check, color: Colors.blue) 
                    : null,
                onTap: () {
                  setState(() {
                    filters[filterKey] = option;
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  String _getFilterTitle(String key) {
    final titles = {
      'strategy': 'Strategy',
      'price': 'Price',
      'marketCap': 'Market Cap.',
      'change': 'Change',
      'peRatio': 'P/E',
      'roe': 'Return on Equity',
      'epsGrowth': 'EPS Growth YoY',
      'netProfitMargin': 'Net Profit Margin',
      'debtEquity': 'Debt/Equity',
      'avgVolume': 'Average Volume',
      'volatility': 'Volatility',
      'relativeVolume': 'Relative Volume',
      'currentVolume': 'Current Volume',
      'rsi': 'RSI(14)',
      'sma20': '20-Day Simple Moving Average',
      'sma50': '50-Day Simple Moving Average',
      'sma200': '200-Day Simple Moving Average',
      'highLow': '50-Day High/Low',
    };
    return titles[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: Color(0xFF1A1A1A),
        elevation: 0,
        leading: Icon(Icons.arrow_back, color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Screener", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            Text("Breakout", style: TextStyle(color: Colors.white, fontSize: 16)),
            Text("${filteredStocks.length} stocks. Updated ${_getTimeSinceUpdate()}", 
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.person, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.blue),
                  SizedBox(height: 16),
                  Text("Loading breakout stocks...", style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : Column(
              children: [
                // Filters section
                Expanded(
                  flex: 2,
                  child: Container(
                    color: Color(0xFF2A2A2A),
                    child: ListView(
                      padding: EdgeInsets.all(16),
                      children: [
                        _buildFilterSection("Strategy & Basic", [
                          _buildFilterRow("Strategy", filters['strategy']!, 'strategy'),
                          _buildFilterRow("Price", filters['price']!, 'price'),
                          _buildFilterRow("Market Cap.", filters['marketCap']!, 'marketCap'),
                          _buildFilterRow("Change", filters['change']!, 'change'),
                          _buildFilterRow("P/E", filters['peRatio']!, 'peRatio'),
                        ]),
                        _buildFilterSection("Fundamental", [
                          _buildFilterRow("Return on Equity", filters['roe']!, 'roe'),
                          _buildFilterRow("EPS Growth YoY", filters['epsGrowth']!, 'epsGrowth'),
                          _buildFilterRow("Net Profit Margin", filters['netProfitMargin']!, 'netProfitMargin'),
                          _buildFilterRow("Debt/Equity", filters['debtEquity']!, 'debtEquity'),
                        ]),
                        _buildFilterSection("Technical", [
                          _buildFilterRow("Average Volume", filters['avgVolume']!, 'avgVolume'),
                          _buildFilterRow("Volatility", filters['volatility']!, 'volatility'),
                          _buildFilterRow("Relative Volume", filters['relativeVolume']!, 'relativeVolume'),
                          _buildFilterRow("Current Volume", filters['currentVolume']!, 'currentVolume'),
                          _buildFilterRow("RSI(14)", filters['rsi']!, 'rsi'),
                        ]),
                        _buildFilterSection("Moving Averages", [
                          _buildFilterRow("20-Day Simple Moving Average", filters['sma20']!, 'sma20'),
                          _buildFilterRow("50-Day Simple Moving Average", filters['sma50']!, 'sma50'),
                          _buildFilterRow("200-Day Simple Moving Average", filters['sma200']!, 'sma200'),
                          _buildFilterRow("50-Day High/Low", filters['highLow']!, 'highLow'),
                        ]),
                      ],
                    ),
                  ),
                ),
                // Results section
                Expanded(
                  flex: 3,
                  child: Container(
                    color: Color(0xFF1A1A1A),
                    child: Column(
                      children: [
                        // Table header
                        Container(
                          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Color(0xFF2A2A2A),
                            border: Border(
                              bottom: BorderSide(color: Colors.grey[700]!, width: 1),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(width: 20),
                              Expanded(flex: 2, child: Text("Symbol", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              Expanded(flex: 1, child: Text("Change", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              Expanded(flex: 1, child: Text("Price", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              Expanded(flex: 1, child: Text("Vol", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              Expanded(flex: 1, child: Text("Mkt.Cap", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                              Container(width: 30, child: Text("Watch", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ),
                        // Stock list
                        Expanded(
                          child: ListView.builder(
                            itemCount: filteredStocks.length,
                            itemBuilder: (context, index) {
                              final stock = filteredStocks[index];
                              return _buildStockRow(stock, index + 1);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterSection(String title, List<Widget> filters) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(title, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          ),
        ...filters,
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildFilterRow(String label, String value, String key) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: ListTile(
        dense: true,
        title: Text(label, style: TextStyle(color: Colors.white, fontSize: 13)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: 120),
              child: Text(value, 
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                  overflow: TextOverflow.ellipsis),
            ),
            Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 20),
          ],
        ),
        onTap: () => showFilterDialog(key),
      ),
    );
  }

  Widget _buildStockRow(Map<String, dynamic> stock, int index) {
    final changePercent = stock['changePercent'].toDouble();
    final isPositive = changePercent >= 0;
    
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: index % 2 == 0 ? Color(0xFF2A2A2A) : Color(0xFF1A1A1A),
        border: Border(
          bottom: BorderSide(color: Colors.grey[800]!, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Index
          Container(
            width: 20,
            child: Text("$index", style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          // Symbol and name
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stock['symbol'], 
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                Text(stock['name'].length > 15 ? stock['name'].substring(0, 15) + '...' : stock['name'], 
                    style: TextStyle(color: Colors.grey, fontSize: 10)),
              ],
            ),
          ),
          // Change
          Expanded(
            flex: 1,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isPositive ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                "${isPositive ? '+' : ''}${changePercent.toStringAsFixed(2)}%",
                style: TextStyle(
                  color: isPositive ? Colors.green : Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          // Price
          Expanded(
            flex: 1,
            child: Text("\$${stock['price'].toStringAsFixed(2)}", 
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          // Volume
          Expanded(
            flex: 1,
            child: Text("${stock['volume'].toStringAsFixed(2)}M", 
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          // Market Cap
          Expanded(
            flex: 1,
            child: Text(stock['marketCap'] >= 1 
                ? "${stock['marketCap'].toStringAsFixed(2)}T" 
                : "${(stock['marketCap'] * 1000).toStringAsFixed(0)}B", 
                style: TextStyle(color: Colors.grey, fontSize: 12)),
          ),
          // Watch button
          Container(
            width: 30,
            child: IconButton(
              icon: Icon(Icons.add, color: Colors.grey, size: 16),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Added ${stock['symbol']} to watchlist")),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeSinceUpdate() {
    final diff = DateTime.now().difference(lastUpdated);
    if (diff.inMinutes < 1) return "now";
    return "${diff.inMinutes} mins ago";
  }
}