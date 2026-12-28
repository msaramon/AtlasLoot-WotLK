# AtlasLoot for WotLK 3.3.5a

A community-maintained version of AtlasLootClassic adapted for **World of Warcraft: Wrath of the Lich King (3.3.5a)**.

## Screenshots

A look at AtlasLoot running in-game:

<p align="center">
  <img src="docs/images/atlasloot1.png" alt="AtlasLoot screenshot 1" width="32%">
  <img src="docs/images/atlasloot2.png" alt="AtlasLoot screenshot 2" width="32%">
  <img src="docs/images/atlasloot3.png" alt="AtlasLoot screenshot 3" width="32%">
</p>

## About the Project

This project aims to bring AtlasLootClassic functionality to the WoW WotLK 3.3.5a client.

The addon is based on a backport of AtlasLootClassic 3.4.3, which I originally obtained as **version 6.0.0**.

Since then, I have continued working on the addon, fixing issues, adapting functionality to the older client, and introducing improvements. My maintained version has now reached **v6.1.1**.

This is an independent, community-driven project. My goal is to keep the addon functional, improve compatibility, and make it available to other WotLK players.

## Features & Improvements

- AtlasLoot functionality adapted for WoW WotLK 3.3.5a.
- Support for displaying item models in the older client, using API-related compatibility work and ClassicAPI.
- Fixes and improvements to collection scanning and item visibility.
- Improved handling of missing item metadata and class filters.
- Additional interface customization options.
- Ongoing bug fixes and compatibility improvements.

This project is still a work in progress, and further improvements may be introduced over time.

## Requirements

**Required dependency:**

- [ClassicAPI](https://gitlab.com/tsoukie-3.3.5/classicapi)

ClassicAPI is required for certain functionality, including compatibility-related features used by this addon.

Make sure ClassicAPI is installed and working before using AtlasLoot.

## Installation

1. Download or clone this repository.
2. Extract the addon folders into your WoW `Interface/AddOns` directory.
3. Make sure ClassicAPI is installed.
4. Start the game or reload the UI.
5. Open AtlasLoot and enjoy!

The addon folders included in this repository are:

- `AtlasLootClassic`
- `AtlasLootClassic_Collections`
- `AtlasLootClassic_Crafting`
- `AtlasLootClassic_Data`
- `AtlasLootClassic_DungeonsAndRaids`
- `AtlasLootClassic_Factions`
- `AtlasLootClassic_Options`
- `AtlasLootClassic_PvP`

Install all of these folders together.

## Bug Reports

Found a bug or something that doesn't work correctly?

Please open a [GitHub Issue](https://github.com/msaramon/AtlasLoot-WotLK/issues) and include as much information as possible.

Helpful information includes:

- A description of the problem.
- Steps to reproduce the issue.
- Any error messages from the game.
- Your WoW client version.
- Any relevant screenshots.

Clear bug reports make it easier to investigate and fix problems.

## Feature Requests & Suggestions

Have an idea that could make AtlasLoot better?

Suggestions, improvements, and feature requests are welcome!

You can submit your ideas through the [GitHub Issues](https://github.com/msaramon/AtlasLoot-WotLK/issues) page.

Please check existing issues before creating a new one, so similar suggestions can be discussed together.

## Project History & Attribution

This project started from a WotLK 3.3.5a-compatible version of AtlasLoot that I originally obtained as **version 6.0.0**.

I have since continued developing and modifying the addon, bringing my maintained version to **v6.1.1**.

The inherited `.toc` files list **Jdi** in the Author field and include credits to Daviesh, Lag, Arith, Cellelach, Asurn, Pernicus, Dynaletik, Snowflame0, and many others.

These original attributions and credits are preserved.

Unfortunately, the original repository or source link for the version I obtained could not be located, so the exact provenance of that intermediate version remains unverified.

**Current maintainer:** msaramon  
**Current version:** v6.1.1  
**Target client:** World of Warcraft WotLK 3.3.5a

## Acknowledgements

Special thanks to the original AtlasLootClassic developers and all contributors whose work made this project possible.

Thanks also to the developers of ClassicAPI for providing compatibility functionality that helps bring features to older WoW clients.

## License

This project is distributed under the **GNU General Public License, version 2 (GPL-2.0)**.

See the [LICENSE](LICENSE) file in the root directory for the full license text.
