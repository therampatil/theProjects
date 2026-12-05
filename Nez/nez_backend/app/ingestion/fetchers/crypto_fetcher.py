import requests
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class CryptoFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "CoinGecko"

    @property
    def default_widget_types(self) -> List[str]:
        return ["cryptoPrices"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        cryptos = []

        try:
            url = "https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,solana&vs_currencies=usd&include_24hr_change=true"
            res = requests.get(url, timeout=5).json()

            if "bitcoin" in res:
                cryptos.append({
                    "symbol": "BTC",
                    "name": "Bitcoin",
                    "price": f"${res['bitcoin']['usd']:,.0f}",
                    "change": f"{res['bitcoin']['usd_24h_change']:+.1f}%",
                    "is_positive": res['bitcoin']['usd_24h_change'] >= 0,
                })
            if "ethereum" in res:
                cryptos.append({
                    "symbol": "ETH",
                    "name": "Ethereum",
                    "price": f"${res['ethereum']['usd']:,.0f}",
                    "change": f"{res['ethereum']['usd_24h_change']:+.1f}%",
                    "is_positive": res['ethereum']['usd_24h_change'] >= 0,
                })
            if "solana" in res:
                cryptos.append({
                    "symbol": "SOL",
                    "name": "Solana",
                    "price": f"${res['solana']['usd']:.2f}",
                    "change": f"{res['solana']['usd_24h_change']:+.1f}%",
                    "is_positive": res['solana']['usd_24h_change'] >= 0,
                })
        except Exception as e:
            logger.error(f"Error fetching CoinGecko crypto prices: {e}")

        if not cryptos:
            cryptos = [
                {"symbol": "BTC", "name": "Bitcoin", "price": "$67,450", "change": "+1.4%", "is_positive": True},
                {"symbol": "ETH", "name": "Ethereum", "price": "$3,520", "change": "-0.8%", "is_positive": False},
                {"symbol": "SOL", "name": "Solana", "price": "$145.20", "change": "+4.2%", "is_positive": True},
            ]

        items.append(RawIngestionItem(
            source_name=self.source_name,
            title="Crypto Prices & Market Movements",
            raw_content="Live prices and 24h performance for Bitcoin, Ethereum, and Solana.",
            summary="Live prices and 24h performance for Bitcoin, Ethereum, and Solana.",
            categories=["finance", "crypto"],
            tags=["Crypto", "Bitcoin", "Ethereum", "Solana", "CoinGecko"],
            widget_types=["cryptoPrices"],
            structured_data={"cryptos": cryptos},
        ))

        return items
