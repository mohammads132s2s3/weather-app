
import httpx

from app.core.config import OPENWEATHER_API_KEY

BASE_URL = "https://api.openweathermap.org/data/2.5/weather"
GEOCODING_URL = "https://api.openweathermap.org/geo/1.0/direct"


async def get_current_weather(city: str):
    params = {
        "q": city,
        "appid": OPENWEATHER_API_KEY,
        "units": "metric",
        "lang": "fa",
    }

    async with httpx.AsyncClient(timeout=15) as client:
        response = await client.get(BASE_URL, params=params)
        response.raise_for_status()
        return response.json()


async def search_cities(query: str):
    params = {
        "q": query,
        "limit": 5,
        "appid": OPENWEATHER_API_KEY,
    }

    async with httpx.AsyncClient(timeout=15) as client:
        response = await client.get(GEOCODING_URL, params=params)
        response.raise_for_status()
        results = response.json()

    return [
        {
            "name": item.get("name"),
            "state": item.get("state"),
            "country": item.get("country"),
            "lat": item.get("lat"),
            "lon": item.get("lon"),
        }
        for item in results
    ]
