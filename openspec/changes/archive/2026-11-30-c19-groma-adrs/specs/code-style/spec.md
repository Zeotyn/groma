## MODIFIED Requirements

### Requirement: Style setup after the interview
When no style tool is detected, groma SHALL recommend tools for the detected or chosen stack from the reference table. After the user confirms, groma SHALL create `.editorconfig` and each tool's config as new files, record one ADR per chosen tool with `status: accepted`, and route dependency installs through the install consent flow. The ADR's considered options SHALL be the tools the interview showed the user for that role, under the heading "Options offered in the groma interview"; when the interview showed no alternative, it SHALL read "No alternatives recorded.". A tool whose setup needs editing an existing file SHALL be set up only through a snippet in the findings report.

#### Scenario: Greenfield TypeScript
- **WHEN** the user confirms the recommended tools (EditorConfig, Prettier and typescript-eslint) for a new TypeScript project
- **THEN** `.editorconfig`, `.prettierrc.json` and `eslint.config.js` exist, ADRs "Use Prettier for formatting" and "Use typescript-eslint for linting" are accepted, and the install commands (`npm i -D prettier`, `npm i -D eslint @eslint/js typescript typescript-eslint`) run only after consent, otherwise they are in `.groma/install.sh`

#### Scenario: Only the recommendation shown
- **WHEN** the interview offered Prettier as the only formatter and the user accepted it
- **THEN** the Prettier ADR's options section reads "No alternatives recorded." and names no other formatter

#### Scenario: Tool needs an existing build file
- **WHEN** the user picks Spotless for an existing Gradle project
- **THEN** `build.gradle` is unchanged and the findings report contains the Spotless snippet

#### Scenario: User declines
- **WHEN** the user answers "no tools"
- **THEN** no config file is created and "Enforced by tools" reads "None. Decided in the interview on <date>."
