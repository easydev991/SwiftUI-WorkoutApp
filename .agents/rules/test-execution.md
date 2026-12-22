# Правила запуска тестов в SwiftUI-WorkoutApp

## Один прогон → один отчёт

Полный тест-план (`RunAllTests`) — один раз в конце задачи или для широких изменений. Повторные полные прогоны ради перечитывания вывода ЗАПРЕЩЕНЫ. Перечитывай вывод уже выполненного прогона: xcode MCP (`GetConsoleOutput`, `GetBuildLog`) или вердикт последнего xcresult-бандла:

```sh
xcrun xcresulttool get test-results summary --path "$(ls -td ~/Library/Developer/Xcode/DerivedData/SwiftUI-WorkoutApp-*/Logs/Test/*.xcresult | head -1)"
```

## Сначала точечно

- Во всех вызовах xcode MCP явно передавай `workspaceIdentifier` — идентификатор вида `workspace-…` из ответа `XcodeListWorkspaces` (или из текста ошибки). Активная схема привязана к сессии workspace — в каждой новой сессии получай идентификатор заново.
- Во время итераций запускай только затронутые тесты: `GetTestList` → `RunSomeTests` с 1–2 идентификаторами. Полный прогон (`RunAllTests`) — один раз в конце.

## Без fallback на shell

- **Ошибка вызова MCP** — не повод для fallback: исправь команду и повтори. Прямые shell-команды `xcodebuild`/`xcrun` для сборки и тестов приложения и make-цели `test`/`build` запрещены (`swift test` для локальных пакетов, `xcrun xcresulttool` для чтения результатов и `make check-ios` — исключения: check-ios собирает shell-`xcodebuild` только как источник лога предупреждений компилятора для `check-var-let-for-petprojects`, тесты и остальная сборка — по-прежнему xcode MCP). Если xcode MCP недоступен в списке инструментов сессии — сообщи пользователю.
- Долгая «тишина» при первом ране — норма (холодная сборка), не прерывай; живость проверяй `GetBuildLog`.

## Факты

- Схема: `SwiftUI-WorkoutApp`; тест-план: `SwiftUI-WorkoutApp` (состав таргетов — в AGENTS.md).
- НЕ хардкодь имена девайсов: destination xcode MCP выбирает сам.
- Локальные пакеты — `swift test --package-path SwiftUI-WorkoutApp/Libraries/<Package>` — только SWNetwork и SWKeychain (собираются на macOS). SWModels и SWUtils импортируют UIKit и на macOS не собираются — их тесты гоняй через тест-план xcode MCP (`GetTestList` → таргеты `SWModelsTest`, `SWUtilsTests`).
- Симулятор не загружен → тесты не стартуют. Это ожидаемо, не ретраить.

## Прочее

- После любых изменений кода — `make format` (pre-push хук проверяет `swiftformat --lint`).
