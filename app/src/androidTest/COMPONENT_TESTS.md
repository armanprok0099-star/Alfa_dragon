# Shared Native Compose component tests

`AlfaDragonComponentsTest.kt` covers primary button actions, disabled-state semantics, action-card navigation and confirmation-dialog callbacks.

These tests run through `:app:connectedDebugAndroidTest` on the Android emulator. Keep disabled controls non-interactive; assert their disabled semantics rather than attempting to click them.
