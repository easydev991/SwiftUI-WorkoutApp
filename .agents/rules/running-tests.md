# Справочник команд запуска тестов

Текущие правила (точечно → полный прогон один раз) — см. `.agents/rules/test-execution.md`. Здесь — справочник команд.

Тесты — только через xcode MCP (`GetTestList` → `RunSomeTests`/`RunAllTests`); shell-`xcodebuild` и make-цели для тестов приложения запрещены.

## Точечный прогон (основной путь во время итераций)

`GetTestList` (список тестов активного плана) → `RunSomeTests` по 1–2 идентификаторам:

```json
{ "workspaceIdentifier": "workspace-…",
  "tests": [
    { "targetName": "WorkoutAppTests",
      "testIdentifier": "DefaultsServiceTests/triggerLogoutManuallyTrueCallsAuthHelper()" }
] }
```

## Полный прогон (один раз в конце)

`RunAllTests` с тем же `workspaceIdentifier`.

Тест-план `SwiftUI-WorkoutApp`: WorkoutAppTests, SWNetworkTests, SWModelsTest, CachedAsyncImageTests, SWUtilsTests, SWKeychainTests, ClusteringMapViewTests.

## Локальные пакеты (без симулятора, быстро)

```sh
swift test --package-path SwiftUI-WorkoutApp/Libraries/SWKeychain
swift test --package-path SwiftUI-WorkoutApp/Libraries/SWNetwork
```

SWModels и SWUtils импортируют UIKit и на macOS не собираются — их тесты через тест-план xcode MCP (см. выше).

## После изменений кода

`make format` — обязательно (pre-push хук проверяет `swiftformat --lint`).
