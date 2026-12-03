# Exortal CloudStream repository

CloudStream extensions maintained by Exortal:

- **Fli.cx** — movie, TV, and anime catalog and player integration.
- **Cno.to** — movie and TV search, series episodes, first-party HLS playback, listed-player fallbacks, and subtitles.

Add this repository in CloudStream:
`https://raw.githubusercontent.com/Dragneelisdagoat/FliCxCloudStreamRepo/main/repo.json`

The repository uses stable `repo.json`, `plugins.json`, `FliCx.cs3`, and `CnoTo.cs3` URLs. New package commits automatically refresh each plugin's version, size, and SHA-256 metadata through GitHub Actions. CloudStream can then discover and install newer versions without changing the repository URL.

Enable automatic extension updates in CloudStream for background upgrades. CloudStream caches repository manifests for up to 15 minutes, so a new release may take that long to appear.
