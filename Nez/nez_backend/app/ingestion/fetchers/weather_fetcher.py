import requests
import logging
from typing import List
from app.ingestion.base_fetcher import BaseFetcher, RawIngestionItem

logger = logging.getLogger(__name__)


class WeatherFetcher(BaseFetcher):
    @property
    def source_name(self) -> str:
        return "OpenWeatherMap"

    @property
    def default_widget_types(self) -> List[str]:
        return ["weather"]

    def fetch(self) -> List[RawIngestionItem]:
        items = []
        # Target default locations (New Delhi, Mumbai, Bengaluru)
        locations = [
            {"city": "New Delhi", "lat": 28.6139, "lon": 77.2090},
            {"city": "Mumbai", "lat": 19.0760, "lon": 72.8777},
            {"city": "Bengaluru", "lat": 12.9716, "lon": 77.5946},
        ]

        for loc in locations:
            try:
                url = f"https://api.open-meteo.com/v1/forecast?latitude={loc['lat']}&longitude={loc['lon']}&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min&timezone=auto"
                res = requests.get(url, timeout=5).json()

                current_temp = res['current']['temperature_2m']
                w_code = res['current']['weather_code']
                max_temp = res['daily']['temperature_2m_max'][0]
                min_temp = res['daily']['temperature_2m_min'][0]

                condition = "Clear"
                if w_code in [1, 2, 3]: condition = "Partly Cloudy"
                elif w_code in [45, 48]: condition = "Fog"
                elif 51 <= w_code <= 67: condition = "Rain"
                elif 71 <= w_code <= 77: condition = "Snow"
                elif w_code >= 95: condition = "Thunderstorm"

                # AQI API
                aqi_url = f"https://air-quality-api.open-meteo.com/v1/air-quality?latitude={loc['lat']}&longitude={loc['lon']}&current=european_aqi"
                a_res = requests.get(aqi_url, timeout=5).json()
                current_aqi = int(a_res['current']['european_aqi'])

                aqi_status = "Good"
                if current_aqi > 50: aqi_status = "Moderate"
                if current_aqi > 100: aqi_status = "Unhealthy"
                if current_aqi > 200: aqi_status = "Hazardous"

                structured = {
                    "temperature": f"{int(current_temp)}°C",
                    "condition": condition,
                    "high_low": f"H: {int(max_temp)}° L: {int(min_temp)}°",
                    "city": loc['city'],
                    "aqi": current_aqi,
                    "aqi_status": aqi_status,
                    "pollutant": "PM2.5 / PM10",
                }

                item = RawIngestionItem(
                    source_name=self.source_name,
                    title=f"Weather in {loc['city']}: {int(current_temp)}°C {condition}",
                    raw_content=f"Weather forecast for {loc['city']}: Temperature {current_temp}°C, AQI {current_aqi} ({aqi_status}).",
                    categories=["weather", "essentials"],
                    tags=["Weather", loc['city'], "AQI"],
                    widget_types=["weather"],
                    structured_data=structured,
                )
                items.append(item)
            except Exception as e:
                logger.error(f"Error fetching weather for {loc['city']}: {e}")

        return items
