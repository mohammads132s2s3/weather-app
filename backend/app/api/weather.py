
from fastapi import APIRouter, HTTPException, Query
import httpx

from app.services.weather_service import (
    get_current_weather,
    search_cities,
)

router = APIRouter(
    prefix="/weather",
    tags=["Weather"],
)


@router.get("/test")
async def test_weather():
    return {
        "message": "Weather API is working!",
        "status": "success",
    }


@router.get("/cities")
async def cities(q: str = Query(..., min_length=2)):
    try:
        return await search_cities(q.strip())

    except httpx.HTTPStatusError:
        raise HTTPException(
            status_code=502,
            detail="City search provider error",
        )

    except httpx.RequestError:
        raise HTTPException(
            status_code=503,
            detail="Could not connect to city search provider",
        )


@router.get("/current")
async def current_weather(city: str):
    try:
        return await get_current_weather(city)

    except httpx.HTTPStatusError as error:
        if error.response.status_code == 404:
            raise HTTPException(
                status_code=404,
                detail="City not found",
            )

        raise HTTPException(
            status_code=502,
            detail="Weather provider error",
        )

    except httpx.RequestError:
        raise HTTPException(
            status_code=503,
            detail="Could not connect to weather provider",
        )
