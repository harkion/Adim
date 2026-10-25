# Versioning Adim

This coordinated redesign is version **0.2.0**, build **2**, following the repository's 0.1.0 / 1 baseline. The values live in `Adim.xcodeproj/project.pbxproj`; both app and existing widget targets use the same values for Debug and Release. Info.plist expands MARKETING_VERSION and CURRENT_PROJECT_VERSION. Settings reads the resulting bundle metadata directly.

- Released bug-fix update: increment patch (for example 0.2.1).
- Released feature update: increment minor (for example 0.3.0).
- Each newly distributed test/release build: increment build number once, monotonically.
- Editing, local testing, intermediate compiles and implementation stages do not increment either value.
- Update the short Turkish Settings release notes and RELEASE_NOTES.md only with implemented changes. Verify the built app's Info.plist before distribution.

No release/upload automation was present to replace. No distribution has been performed by this change.
