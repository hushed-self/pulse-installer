# Pulse installer

Installs or updates Pulse from its private GitHub repository into this Home Assistant.

## Use
1. Configuration: fill in **GitHub token** (read-only, Contents, only the Pulse repository). On a new install also the
   **Secrets passphrase**.
2. Leave **Dry run** on, press **Start**, read the **Log**: it lists every file that would be added or updated.
3. Turn **Dry run** off, Save, Start again. The log ends with "Done". Restart Home Assistant.

## Safety
- Every file it replaces is backed up first to `/config/.pulse-install/` (the 5 newest are kept).
- Secrets you already have are never changed (unless **Overwrite secrets** is on).
- If Home Assistant's configuration check fails, everything is put back by itself.
- A wrong passphrase stops it before anything is changed. The passphrase is cleared from the options after every run.
- It never touches the database, `.storage`, backups or files that are not part of Pulse.

Full guide: `GUIDE.md` in the Pulse repository.
