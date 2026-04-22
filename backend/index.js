const express = require("express");
const cors = require("cors");

const fetch = (...args) =>
  import("node-fetch").then(({ default: fetch }) => fetch(...args));

const app = express();
const PORT = 3000;

app.use(cors());

// 🔑 OpenWeather API Key
const API_KEY = "a6b88d947f52dc05a42b70e4a1268d9e";

// 🌍 Weather endpoint (CITY or LOCATION)
app.get("/weather", async (req, res) => {
  const { city, lat, lon } = req.query;

  if (!city && (!lat || !lon)) {
    return res.status(400).json({
      error: "City or latitude/longitude is required",
    });
  }

  try {
    const query = city
      ? `q=${encodeURIComponent(city)}`
      : `lat=${lat}&lon=${lon}`;

    // 🌡 Current weather
    const currentUrl =
      `https://api.openweathermap.org/data/2.5/weather?` +
      `${query}&units=metric&appid=${API_KEY}`;

    const currentRes = await fetch(currentUrl);
    const currentJson = await currentRes.json();

    if (currentJson.cod !== 200) {
      return res.status(currentJson.cod).json({
        error: currentJson.message || "OpenWeather error",
      });
    }

    // ⏰ Forecast (3-hour steps)
    const forecastUrl =
      `https://api.openweathermap.org/data/2.5/forecast?` +
      `${query}&units=metric&appid=${API_KEY}`;

    const forecastRes = await fetch(forecastUrl);
    const forecastJson = await forecastRes.json();

    // 🕒 Hourly → next ~24 hours (8 × 3h)
    const hourly = forecastJson.list.slice(0, 8).map(item => ({
      dt: item.dt,
      temp: item.main.temp,
      pop: item.pop ?? 0,
      weather: item.weather,
    }));

    // 📅 Daily (1 per day)
    const dailyMap = {};
    forecastJson.list.forEach(item => {
      const date = item.dt_txt.split(" ")[0];
      if (!dailyMap[date]) dailyMap[date] = item;
    });

    const daily = Object.values(dailyMap).slice(0, 7).map(item => ({
      dt: item.dt,
      temp: {
        min: item.main.temp_min,
        max: item.main.temp_max,
      },
      weather: item.weather,
    }));

    res.json({
      cityName: currentJson.name,
      current: currentJson,
      hourly,
      daily,
      alerts: [],
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Server error" });
  }
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Backend running on all interfaces on port ${PORT}`);
});

