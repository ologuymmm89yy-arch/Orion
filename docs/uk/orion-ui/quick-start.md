# Швидкий старт: Roblox Studio

Цей приклад використовує стандартний клієнтський спосіб роботи з
ModuleScript у Roblox Studio.

## 1. Додай бібліотеку

1. У `ReplicatedStorage` створи `ModuleScript` з назвою `Orion`.
2. Встав у нього актуальний вміст файлу [`source`](https://github.com/ologuymmm89yy-arch/Orion/blob/main/source).
3. У `StarterPlayer > StarterPlayerScripts` створи `LocalScript`.

## 2. Підключи бібліотеку з LocalScript

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OrionLib = require(ReplicatedStorage:WaitForChild("Orion"))

local Window = OrionLib:MakeWindow({
    Name = "Мій перший Orion UI",
    Language = "uk",
    SaveConfig = false,
})

local Home = Window:MakeTab({ Name = "Головна" })

Home:AddParagraph(
    "Вітаємо",
    "Цей інтерфейс працює на клієнті."
)

Home:AddButton({
    Name = "Привітатися",
    Callback = function()
        print("Вітаю від Orion UI")
    end,
})
```

Запусти проєкт у Studio та відкрий **View > Output**, щоб побачити повідомлення
з callback.

## Розділяй відповідальність

Бібліотека відображає елементи керування та викликає callbacks. Вона не
надає ігрові системи, збереження чи серверні повноваження. Важливі зміни гри
перевіряй на сервері власним кодом і RemoteEvents.

## Далі

- [Повна довідка Orion UI](https://github.com/ologuymmm89yy-arch/Orion/blob/main/Documentation.md)
- [Відео про Luau та Roblox](/uk/resources/videos#luau-та-roblox)
- [Документація Roblox Creator](https://create.roblox.com/docs)
