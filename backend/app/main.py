from fastapi import FastAPI
from app.api.weather import router as weather_router

app = FastAPI(
    title="Weather App API",
    description="Weather application backend",
    version="1.0.0"
)


@app.get("/")
async def root():
    return {
        "message": "Welcome to Weather App API",
        "status": "running"
    }


@app.get("/health")
async def health_check():
    return {"status": "healthy"}


app.include_router(weather_router)