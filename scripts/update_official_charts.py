#!/usr/bin/env python3
"""Refresh cached official top charts from the Streaming Availability API."""

import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "popular-charts.json"
BASE_URL = "https://api.movieofthenight.com/v4/shows/top"
SERVICES = ("netflix", "prime", "apple")
SHOW_TYPES = ("movie", "series")


def tmdb_numeric_id(value: object) -> int | None:
    if value is None:
        return None
    matches = re.findall(r"\d+", str(value))
    return int(matches[-1]) if matches else None


def get_chart(api_key: str, country: str, service: str, show_type: str) -> list[dict]:
    query = urlencode({
        "country": country,
        "service": service,
        "show_type": show_type,
    })
    request = Request(
        f"{BASE_URL}?{query}",
        headers={"X-API-Key": api_key, "Accept": "application/json"},
    )
    try:
        with urlopen(request, timeout=30) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except HTTPError as error:
        raise RuntimeError(f"Chart request failed ({error.code}) for {service}/{show_type}.") from None
    except (URLError, TimeoutError, json.JSONDecodeError) as error:
        raise RuntimeError(f"Chart request failed for {service}/{show_type}: {type(error).__name__}.") from None

    if not isinstance(payload, list):
        raise RuntimeError(f"Unexpected chart response for {service}/{show_type}.")

    entries = []
    for rank, item in enumerate(payload[:10], start=1):
        if not isinstance(item, dict):
            continue
        title = item.get("title")
        tmdb_id = tmdb_numeric_id(item.get("tmdbId"))
        if not isinstance(title, str) or not title.strip() or tmdb_id is None:
            continue
        image_set = item.get("imageSet") or {}
        vertical_poster = image_set.get("verticalPoster") or {}
        poster = vertical_poster.get("w360") or vertical_poster.get("w240")
        year = item.get("releaseYear") if show_type == "movie" else item.get("firstAirYear")
        entries.append({
            "id": tmdb_id,
            "type": show_type,
            "title": title.strip(),
            "year": year if isinstance(year, int) else None,
            "poster": poster if isinstance(poster, str) else None,
            "rank": rank,
        })

    if not entries:
        raise RuntimeError(f"No chart titles returned for {service}/{show_type}; keeping the previous feed.")
    return entries


def main() -> int:
    api_key = os.environ.get("STREAMING_AVAILABILITY_API_KEY", "").strip()
    if not api_key:
        print("STREAMING_AVAILABILITY_API_KEY is not set; leaving the existing chart feed untouched.")
        return 0

    country = os.environ.get("CNO_CHART_COUNTRY", "us").strip().lower()
    if not re.fullmatch(r"[a-z]{2}", country):
        print("CNO_CHART_COUNTRY must be a two-letter country code.", file=sys.stderr)
        return 1

    services = {}
    try:
        for service in SERVICES:
            services[service] = {
                "movies": get_chart(api_key, country, service, "movie"),
                "series": get_chart(api_key, country, service, "series"),
            }
    except RuntimeError as error:
        print(str(error), file=sys.stderr)
        return 1

    document = {
        "country": country,
        "generatedAt": datetime.now(timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z"),
        "services": services,
    }
    OUTPUT.write_text(json.dumps(document, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Updated official daily charts for {country.upper()} ({len(SERVICES) * len(SHOW_TYPES)} API requests).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
