# Games and apps

OrionOS includes Steam and Wine/Proton compatibility tools. Proton can run
many Windows games, but compatibility depends on the game, drivers, launcher,
and anti-cheat software.

## Games

- Enable Steam Play/Proton for the games you want to try.
- Check the specific game on [ProtonDB](https://www.protondb.com/) first.
- Check anti-cheat support with the game developer. Do not attempt to bypass
  anti-cheat or account restrictions.
- GameMode and MangoHUD are available for performance tuning and statistics.

## App installation and isolation

1. Prefer signed packages from the official Arch repositories for system
   components.
2. For third-party desktop apps, use Flatpak from Flathub when available.
3. Review Flatpak permissions in Flatseal and grant only what an app needs.
4. A developer website download is not automatically trusted. Running an
   AppImage or script directly does not put it in the Flatpak sandbox.

Flatpak limits an app's access to the host, but permissions vary by app.
Steam/Proton games are not automatically placed in an extra sandbox, to avoid
breaking compatibility.

<VideoPlaceholder
  title="Flatseal - The Essential Flatpak"
  video-id="IfDUXZfDhEI"
/>

<VideoPlaceholder
  title="Installing Games on Linux With Lutris"
  video-id="KXA1KqPmmYU"
/>
