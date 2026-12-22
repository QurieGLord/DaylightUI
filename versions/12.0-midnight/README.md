# Midnight 12.0+ (`Interface: 120000`) — План адаптации

Заготовка под будущий порт DaylightUI на актуальный клиент Midnight (`SavedVariables: DaylightUI12DB`).

## Ключевые отличия современного API (Dragonflight / TWW / Midnight)
- **Backdrop**: обязательный `BackdropTemplate` (`Mixin(frame, BackdropTemplateMixin)`) для фреймов с `SetBackdrop`.
- **Edit Mode**: интеграция с `EditModeManagerFrame` вместо ручного перехвата базовых якорей панелей.
- **API-пространства**: `C_Container`, `C_Spell`, `C_Item`, `C_AddOns`, `C_CurrencyInfo`, `C_UnitAuras`, `C_NamePlate`.
- **Классы**: добавление `EVOKER` (иконка + градиент) и современных классовых ресурсов.
- **Окна**: `PlayerSpellsFrame` (таланты/специализация/книга заклинаний), новый `AuctionHouseFrame`, `ObjectiveTrackerFrame`, `WorldMapFrame` (`MapCanvas`).
- **Combat / Secret Values (12.0)**: учёт ограничений Midnight на доступ аддонов к боевым данным.
