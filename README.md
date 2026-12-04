# Exortal CloudStream repository

CloudStream extensions maintained by Exortal:

- **Fli.cx** — movie, TV, and anime catalog and player integration.
- **Cno.to** — movie and TV search, series episodes, first-party HLS playback, listed-player fallbacks, and subtitles.
- **KotoPlay** — anime and movie catalog, complete episode lists, subtitle tracks, and player fallbacks.

Add this repository in CloudStream:
`https://raw.githubusercontent.com/Dragneelisdagoat/FliCxCloudStreamRepo/main/repo.json`

The repository uses stable `repo.json`, `plugins.json`, `FliCx.cs3`, `CnoTo.cs3`, and `KotoPlay.cs3` URLs. New package commits automatically refresh each plugin's version, size, and SHA-256 metadata through GitHub Actions. CloudStream can then discover and install newer versions without changing the repository URL.

Enable automatic extension updates in CloudStream for background upgrades. CloudStream caches repository manifests for up to 15 minutes, so a new release may take that long to appear.

Cno.to's Netflix, Prime Video, and Apple TV popularity rows are refreshed daily from the Streaming Availability API's official top charts. To enable the feed, add a repository Actions secret named `STREAMING_AVAILABILITY_API_KEY`. The workflow makes six API calls per daily refresh (movies and series for each service), about 180 calls per month. The default chart country is the US; set the repository Actions variable `CNO_CHART_COUNTRY` to another two-letter country code if desired.
