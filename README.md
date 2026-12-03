# Exortal CloudStream repository

Fli.cx movie, TV, and anime extension maintained by Exortal.

Add this repository in CloudStream:
`https://raw.githubusercontent.com/Dragneelisdagoat/FliCxCloudStreamRepo/main/repo.json`

The repository uses stable `repo.json`, `plugins.json`, and `FliCx.cs3` URLs. New package commits automatically refresh the version, size, and SHA-256 metadata through GitHub Actions. CloudStream can then discover and install the newer version without changing the repository URL.

Enable automatic extension updates in CloudStream for background upgrades. CloudStream caches repository manifests for up to 15 minutes, so a new release may take that long to appear.
