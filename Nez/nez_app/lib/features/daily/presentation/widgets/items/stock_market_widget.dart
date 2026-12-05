import 'package:flutter/material.dart';
import '../../../../../core/theme/nez_colors.dart';
import '../../../../../core/theme/nez_typography.dart';
import '../../../data/daily_widget_models.dart';
import '../widget_detail_modal.dart';

class StockMarketWidget extends StatelessWidget {
  final DashboardWidget widgetData;
  final Map<String, dynamic>? widgetsContent;
  final VoidCallback? onDelete;

  const StockMarketWidget({
    super.key,
    required this.widgetData,
    this.widgetsContent,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (widgetData.type.name == 'goldPrice' || widgetData.type.name == 'silverPrice') {
      final bullionData = widgetsContent?['bullion'] as Map<String, dynamic>?;
      final rawRates = bullionData?['rates'] as List<dynamic>?;
      final rates = (rawRates != null && rawRates.isNotEmpty)
          ? rawRates.take(3).toList()
          : [
              {"city": "New Delhi", "gold_24k": "₹73,450/10g", "silver": "₹84,200/kg"},
              {"city": "Mumbai", "gold_24k": "₹73,300/10g", "silver": "₹84,100/kg"},
              {"city": "Bengaluru", "gold_24k": "₹73,400/10g", "silver": "₹84,350/kg"},
            ];

      return Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.strokeLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.circle_rounded, size: 18, color: Colors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'GOLD & SILVER BULLION RATES',
                          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) GestureDetector(onTap: onDelete, child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted)),
              ],
            ),
            SizedBox(height: 12),
            if (rates.isEmpty) Text('Loading rates...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
            else Row(
              children: rates.map((r) {
                final rate = r as Map<String, dynamic>;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: r == rates.last ? 0 : 8.0),
                    child: InkWell(
                      onTap: () {
                        WidgetDetailModal.show(
                          context: context,
                          title: 'Bullion Rates - ${rate['city']}',
                          category: 'Gold & Silver Rates',
                          icon: Icons.circle_rounded,
                          iconColor: Colors.amber,
                          subtitle: 'City: ${rate['city']}',
                          body: 'Spot prices for 24K Gold and Fine Silver in ${rate['city']}.',
                          keyValues: {
                            "24K Gold": rate['gold_24k'] ?? '--',
                            "Silver": rate['silver'] ?? '--',
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(rate['city'] ?? '--', style: NezTextStyle.displayLarge(fontSize: 13)),
                            SizedBox(height: 2),
                            Text('24K: ${rate['gold_24k']}', style: NezTextStyle.bodySmall(fontSize: 11, color: Colors.amber).copyWith(fontWeight: FontWeight.bold)),
                            Text('Ag: ${rate['silver']}', style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.muted)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    if (widgetData.type.name == 'cryptoPrices') {
      final cryptoData = widgetsContent?['crypto'] as Map<String, dynamic>?;
      final rawCryptos = cryptoData?['cryptos'] as List<dynamic>?;
      final cryptos = (rawCryptos != null && rawCryptos.isNotEmpty)
          ? rawCryptos.take(3).toList()
          : [
              {"symbol": "BTC", "price": "\$64,250", "change": "+2.4%", "is_positive": true, "name": "Bitcoin"},
              {"symbol": "ETH", "price": "\$2,780", "change": "+1.8%", "is_positive": true, "name": "Ethereum"},
              {"symbol": "SOL", "price": "\$152", "change": "+4.1%", "is_positive": true, "name": "Solana"},
            ];

      return Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.strokeLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.currency_bitcoin_rounded, size: 18, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'CRYPTO PRICES (24H)',
                          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) GestureDetector(onTap: onDelete, child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted)),
              ],
            ),
            SizedBox(height: 12),
            if (cryptos.isEmpty) Text('Loading crypto prices...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
            else Row(
              children: cryptos.map((c) {
                final coin = c as Map<String, dynamic>;
                final isPos = coin['is_positive'] ?? true;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: c == cryptos.last ? 0 : 8.0),
                    child: InkWell(
                      onTap: () {
                        WidgetDetailModal.show(
                          context: context,
                          title: '${coin['name']} (${coin['symbol']})',
                          category: 'Crypto Market Rate',
                          icon: Icons.currency_bitcoin_rounded,
                          iconColor: Colors.orange,
                          subtitle: 'Price: ${coin['price']}',
                          body: '${coin['name']} is trading at ${coin['price']} with a 24-hour price change of ${coin['change']}.',
                          keyValues: {
                            "Price": coin['price'] ?? '--',
                            "24h Change": coin['change'] ?? '--',
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(coin['symbol'] ?? '--', style: NezTextStyle.displayLarge(fontSize: 13)),
                            SizedBox(height: 2),
                            Text(coin['price'] ?? '--', style: NezTextStyle.bodySmall(fontSize: 11, color: context.colors.ink)),
                            Text(coin['change'] ?? '--', style: NezTextStyle.bodySmall(fontSize: 10.5, color: isPos ? context.colors.success : context.colors.coral).copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    if (widgetData.type.name == 'stockWatchlist') {
      final watchData = widgetsContent?['watchlist'] as Map<String, dynamic>?;
      final rawStocks = watchData?['stocks'] as List<dynamic>?;
      final stocks = (rawStocks != null && rawStocks.isNotEmpty)
          ? rawStocks.take(3).toList()
          : [
              {"symbol": "RELIANCE", "price": "₹2,980.50", "change": "+1.2%", "is_positive": true},
              {"symbol": "TCS", "price": "₹4,210.00", "change": "+0.8%", "is_positive": true},
              {"symbol": "HDFCBANK", "price": "₹1,640.20", "change": "-0.4%", "is_positive": false},
            ];

      return Container(
        margin: EdgeInsets.only(bottom: 14),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.strokeLight, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.show_chart_rounded, size: 18, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'MY STOCK WATCHLIST',
                          style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onDelete != null) GestureDetector(onTap: onDelete, child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted)),
              ],
            ),
            SizedBox(height: 12),
            if (stocks.isEmpty) Text('Loading watchlist...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
            else Row(
              children: stocks.map((s) {
                final stock = s as Map<String, dynamic>;
                final isPos = stock['is_positive'] ?? true;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: s == stocks.last ? 0 : 8.0),
                    child: InkWell(
                      onTap: () {
                        WidgetDetailModal.show(
                          context: context,
                          title: stock['symbol'] ?? 'Stock Ticker',
                          category: 'Equity Watchlist',
                          icon: Icons.show_chart_rounded,
                          iconColor: Colors.blue,
                          subtitle: 'Price: ${stock['price']}',
                          body: '${stock['symbol']} equity price update. Trading at ${stock['price']} (${stock['change']}).',
                          keyValues: {
                            "Symbol": stock['symbol'] ?? '--',
                            "Price": stock['price'] ?? '--',
                            "Change": stock['change'] ?? '--',
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: context.colors.canvas, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(stock['symbol'] ?? '--', style: NezTextStyle.displayLarge(fontSize: 13)),
                            SizedBox(height: 2),
                            Text(stock['price'] ?? '--', style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.ink)),
                            Text(stock['change'] ?? '--', style: NezTextStyle.bodySmall(fontSize: 10.5, color: isPos ? context.colors.success : context.colors.coral).copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    final marketsData = widgetsContent?['markets'] as Map<String, dynamic>?;
    final rawTickers = marketsData?['tickers'] as List<dynamic>?;
    final tickers = (rawTickers != null && rawTickers.isNotEmpty)
        ? rawTickers.take(3).toList()
        : [
            {"symbol": "NIFTY 50", "value": "24,850.30", "change_pct": "+0.65%", "is_positive": true},
            {"symbol": "SENSEX", "value": "81,520.10", "change_pct": "+0.52%", "is_positive": true},
            {"symbol": "BANK NIFTY", "value": "51,240.80", "change_pct": "-0.18%", "is_positive": false},
          ];

    return Container(
      margin: EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.strokeLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.trending_up_rounded, size: 18, color: context.colors.success),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'STOCK MARKET TICKERS',
                        style: NezTextStyle.eyebrow(color: context.colors.ink, fontSize: 10).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.close_rounded, size: 16, color: context.colors.muted),
                ),
            ],
          ),
          SizedBox(height: 12),
          if (tickers.isEmpty)
            Text('Loading market tickers...', style: NezTextStyle.bodySmall(color: context.colors.muted, fontSize: 13))
          else
            Row(
              children: tickers.map((t) {
                final ticker = t as Map<String, dynamic>;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: t == tickers.last ? 0 : 8.0),
                    child: _StockTickerCard(
                      symbol: ticker['symbol'] ?? '--',
                      value: ticker['value'] ?? '--',
                      change: ticker['change_pct'] ?? '--',
                      isPositive: ticker['is_positive'] ?? true,
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _StockTickerCard extends StatelessWidget {
  final String symbol;
  final String value;
  final String change;
  final bool isPositive;

  const _StockTickerCard({
    required this.symbol,
    required this.value,
    required this.change,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        WidgetDetailModal.show(
          context: context,
          title: symbol,
          category: 'Market Index Update',
          icon: Icons.trending_up_rounded,
          iconColor: context.colors.success,
          subtitle: 'Current Level: $value',
          body: '$symbol benchmark index is currently trading at $value ($change).',
          keyValues: {
            "Symbol": symbol,
            "Level": value,
            "Change": change,
          },
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: context.colors.canvas,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(symbol, style: NezTextStyle.displayLarge(fontSize: 13.5)),
            SizedBox(height: 2),
            Text(value, style: NezTextStyle.bodySmall(fontSize: 10.5, color: context.colors.ink)),
            SizedBox(height: 4),
            Text(
              change,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: isPositive ? context.colors.success : context.colors.coral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
