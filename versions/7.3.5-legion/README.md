# Legion 7.3.5 (`Interface: 70300`) — План адаптации

Заготовка под будущий порт DaylightUI на Legion 7.3.5 (отдельный `SavedVariables: DaylightUI735DB`).

## Ключевые отличия от 5.4.8 (MoP)
- **Nameplates**: переход на `C_NamePlate` (`NAME_PLATE_UNIT_ADDED` / `NAME_PLATE_UNIT_REMOVED`) и `C_NamePlate.GetNamePlateForUnit(unit)`.
- **UnitFrames**: добавление класса `DEMONHUNTER` (иконка `demonhunter-round.tga` + градиент) и ресурсов (`Insanity`, `Fury`, `Pain`, `Maelstrom`, `Lunar Power`).
- **ActionBars / Artifact**: `ArtifactWatchBar`, `HonorWatchBar`, `TalkingHeadFrame`, `OrderHallCommandBar`.
- **PVP / Talents**: Honor Talents (`PlayerTalentFramePVPTalents`), World Quests на карте мира.
- **AddOns**: обновление скинов под Legion-версии `Details`, `Skada`, `Bagnon`, `Gladius` / `sArena`, `Auctionator`.
