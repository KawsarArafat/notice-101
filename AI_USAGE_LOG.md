# AI Usage Log

This log records the assessment request and the implementation approval received in this conversation. Future prompts that materially direct development will be appended in chronological order.

## Prompt 1 ? Assessment implementation request (provided as the attached pasted text)

~~~~text
# Notice 101 – Complete Flutter Assessment Implementation

Act as a senior Flutter developer with strong experience in Flutter architecture, Dart, Riverpod, application design and software testing.

I have attached the original **Assessment Brief PDF**. This document is the primary specification for the project.

Your task is to complete the application according to the assessment requirements and produce a clean, functional, maintainable Flutter project that is ready for submission.

I want professional-quality code that follows normal software development practices. Keep the implementation straightforward, readable and easy to understand. Avoid unnecessary complexity, excessive abstraction, generic boilerplate and code that looks artificially generated.

I must be able to understand, explain, maintain and defend every part of the implementation.

---

# 1. READ THE ASSESSMENT BEFORE CODING

Before writing any code:

1. Read the entire attached PDF.
2. Inspect all four pages.
3. Examine the embedded UI wireframes and screenshots.
4. Understand the functional requirements, technical stack, sample JSON and deliverables.
5. Inspect the existing project directory and all relevant source files.
6. Identify existing implementations, dependencies and unfinished features.

Treat the PDF as the primary source of truth.

Do not ignore requirements because they are not repeated in this prompt.

If any requirement is unclear or contradictory, explain the issue and recommend a solution before making assumptions.

Important timing detail:
- Page 2 explicitly requires a five-second loading demonstration.
- Page 3 mentions an approximately half-second mock API response.

Implement a configurable delay so both expectations can be demonstrated. Use five seconds for the required loading-state verification.

The PDF states that there should be 12 notices, but only provides five complete examples. Preserve the five supplied examples and create seven additional fictional notices with the same structure.

Do not invent real institutional information.

---

# 2. PROJECT OBJECTIVE

Build a small student notice board application called Notice 101.

Students should be able to:

- View all notices.
- View unread notices.
- Identify unread notices immediately.
- Open a notice by tapping its card.
- Read the full notice without navigating to another screen.
- Automatically mark an unread notice as read when opened.
- Mark all notices as read.
- Refresh the notice list.
- Recover gracefully from failed save operations.
- Retain read status after restarting the application.

The application should contain one main notice-list screen with expandable notice cards.

Do not create a separate notice details screen.

---

# 3. REQUIRED TECHNOLOGY STACK

Use the following technologies:

- Flutter (latest stable version compatible with Dart 3).
- Dart 3.
- flutter_riverpod.
- riverpod_annotation.
- riverpod_generator.
- go_router.
- dio.
- freezed.
- freezed_annotation.
- json_serializable.
- json_annotation.
- easy_localization.
- shared_preferences for local persistence.

Use Riverpod code generation where appropriate.

Run the required code-generation commands and ensure generated files are present.

Do not manually edit generated files.

Avoid introducing additional dependencies unless they provide a clear benefit.

---

# 4. PROJECT ARCHITECTURE

Use feature-based architecture.

Recommended structure:

lib/
  main.dart
  app.dart

  core/
    theme/
      app_theme.dart
      app_colors.dart
      app_spacing.dart

    localization/
      locale_provider.dart

    router/
      app_router.dart

  features/
    notices/
      data/
        datasources/
          mock_notice_api.dart
        models/
          notice_model.dart
        repositories/
          notice_repository_impl.dart

      domain/
        entities/
          notice.dart
        repositories/
          notice_repository.dart

      presentation/
        providers/
          notice_provider.dart
        screens/
          notice_screen.dart
        widgets/
          notice_card.dart
          notice_filter.dart
          notice_skeleton.dart
          empty_state.dart
          error_state.dart

  l10n/
    en-US.json
    bn-BD.json

assets/
  data/
    notices.json

You may adjust the structure if there is a strong technical reason.

Architectural rules:

- Presentation must never directly import the data layer.
- Define repository contracts in the domain layer.
- Implement repository contracts in the data layer.
- Keep API communication outside widgets.
- Use Riverpod for application state.
- Keep widgets focused on presentation.
- Keep business logic out of UI components.
- Avoid unnecessary architectural layers.

Do not overengineer this small application.

---

# 5. DATA MODEL AND MOCK API

Use the notice structure provided in the PDF.

Each notice must contain:

- id
- category
- title_en
- title_bn
- body_en
- body_bn
- published_at
- is_read

Create a JSON file containing 12 fictional notices.

Preserve the five original examples exactly, including their original English and Bangla content.

Implement a local mock API using Dio with a mock adapter or an equivalent fake API implementation.

Required endpoints:

GET /notices

Returns all notices.

GET /notices?filter=unread

Returns only unread notices.

POST /notices/{id}/read

Marks an individual notice as read.

POST /notices/read-all

Marks all notices as read.

Expected response formats should follow the PDF:

GET response:

{
  "server_time": "...",
  "notices": []
}

Individual read response:

{
  "id": "n_001",
  "is_read": true
}

Mark-all response:

{
  "updated": 5
}

The mock API must maintain its own in-memory read state.

After a successful save operation, subsequent GET requests must return the updated state.

Do not connect to a real backend or introduce real API keys.

---

# 6. STATE MANAGEMENT

Use Riverpod to manage application state.

Implement proper loading, data and error states.

The provider should manage:

- Notice collection.
- Current filter.
- Expanded notice ID.
- Unread count.
- Loading status.
- Refresh status.
- Save operation status.
- Error state.

Keep the implementation understandable.

Avoid creating complicated state-management abstractions for simple operations.

## Individual optimistic mark-as-read

This is a critical requirement.

When a student taps an unread notice:

1. Preserve its previous state.
2. Immediately update the UI to mark it as read.
3. Immediately decrease the unread count.
4. Expand the notice to show its full body.
5. Send the save request to the repository.
6. If successful, retain the updated state.
7. If unsuccessful, restore the exact previous state.
8. Restore the unread count.
9. Show a friendly snackbar with a Retry action.

Do not wait for the API response before updating the UI.

Do not display raw exceptions.

## Mark all read

Implement optimistic mark-all-read using the same principle.

1. Preserve the previous state of all notices.
2. Immediately mark all notices as read.
3. Immediately set the unread count to zero.
4. Send the repository request.
5. Retain the updated state on success.
6. Restore the exact previous state on failure.
7. Show a friendly error snackbar with Retry.

Do not simply mark every notice unread after a failed request. Some notices may already have been read.

## Prevent duplicate operations

Protect against:

- Multiple taps on the same notice.
- Multiple simultaneous save requests.
- Multiple mark-all-read operations.
- Conflicting individual and bulk operations.

Use simple, appropriate operation guards.

Ensure rollback does not overwrite newer successful state changes.

---

# 7. LOCAL PERSISTENCE

Read status must survive an application restart.

Use shared_preferences or another suitable lightweight local storage solution.

Store successfully saved read-state information.

Recommended approach:

- Keep a collection of read notice IDs.
- Load the original JSON when the application starts.
- Load saved read IDs from local storage.
- Merge saved state with the original JSON data.
- Display the resulting notice collection.

Ensure that failed save operations do not permanently store an unsuccessful state.

The mock API should retain its in-memory state during the current application session.

The repository should coordinate API updates and local persistence.

Test persistence by restarting the application.

---

# 8. USER INTERFACE DESIGN

Follow the wireframes in the attached PDF closely.

The design should feel like a real, simple student application.

Use the suggested palette:

Primary: #0891B2

Light surface: #E6F6FA

Main text: #0F2530

Error: #E5484D

Design requirements:

- Calm and minimal interface.
- Clear typography.
- Rounded notice cards.
- Appropriate spacing.
- Subtle borders.
- Clear visual distinction between read and unread notices.
- Responsive layout.
- Proper dark-mode support.

## Notice list

Display:

- Screen title: Notices.
- Mark all read action.
- All filter.
- Unread filter.
- Unread count badge.
- Notice cards.

Each card should display:

- Category icon or visual indicator.
- Notice title.
- Publication time.
- Category.
- Unread indicator when applicable.

Unread notices should have stronger typography and a visible New label.

Read notices should appear slightly muted.

Unread status must not depend on color alone.

## Expanded notice

When a user taps a notice:

- Expand the existing card.
- Display the complete message.
- Keep the user on the same screen.
- Mark unread notices as read immediately.
- Update the unread count immediately.

Tapping another notice should behave consistently.

## Snackbar

For failed save operations:

- Display a friendly message.
- Provide a Retry action.
- Do not expose raw exception messages.
- Restore the previous UI state.

---

# 9. LOADING, EMPTY AND ERROR STATES

Implement all three states.

## Loading state

- Display skeleton placeholders.
- Keep the skeleton visible during the configured five-second demonstration delay.
- Avoid using a circular loader as a replacement for the required skeleton design.

## Empty state

Display a friendly empty view.

Suggested English text:

"No notices yet"

"New notices from your school show up here."

The Unread filter should display:

"You're all caught up"

when no unread notices exist.

## Error state

Display:

"Couldn't load notices"

"Check your connection and try again."

Provide a Retry button.

The Retry button must actually perform the fetch again.

Do not confuse an empty response with an API error.

Use the debug failure switch for reliable testing.

---

# 10. DEBUG FAILURE SWITCH

The PDF requires deterministic one-time failures.

Implement simple debug controls for:

- Next load fails once.
- Next save fails once.

For example:

failNextLoad = false;
failNextSave = false;

When activated:

- The next corresponding operation should fail.
- The failure flag should reset automatically.
- Subsequent requests should work normally.

Do not use random errors.

Make the failure controls easy to access during development without exposing unnecessary debug controls in the normal student interface.

Verify individual save rollback and mark-all rollback.

---

# 11. PULL TO REFRESH

Implement pull-to-refresh.

Requirements:

- Allow users to refresh the notice collection.
- Show appropriate refresh feedback.
- Retrieve updated mock API data.
- Preserve locally stored read status.
- Handle refresh failures gracefully.

Ensure refresh does not cause inconsistent UI states.

---

# 12. LOCALIZATION

Use Easy Localization.

Support:

- English.
- Bangla.

All user-facing text must come from localization files.

Do not hard-code interface strings in widgets.

Translate:

- Screen titles.
- Filter labels.
- Notice labels.
- Category names where appropriate.
- Empty-state messages.
- Error messages.
- Snackbar messages.
- Buttons.
- Retry actions.

Make sure Bangla text renders correctly.

---

# 13. THEME SUPPORT

Implement light and dark themes.

Use centralized theme definitions.

Colors, spacing, typography and component styling should come from the theme.

Avoid scattering arbitrary color values and padding values throughout widgets.

Ensure that notice cards, filter chips, snackbars and empty/error states remain readable in both themes.

---

# 14. CODE QUALITY AND IMPLEMENTATION STYLE

This is extremely important.

Write code as an experienced developer would maintain a real application.

Follow these principles:

1. Prefer straightforward solutions over clever or unnecessarily complicated ones.
2. Use meaningful variable, method and class names.
3. Keep methods focused on a single responsibility.
4. Extract widgets when it improves readability or reuse.
5. Avoid unnecessary abstraction.
6. Avoid duplicated logic.
7. Avoid excessive comments that simply describe obvious code.
8. Add comments where implementation decisions or non-obvious behavior need explanation.
9. Avoid deeply nested conditional expressions.
10. Avoid unnecessarily long widgets.
11. Avoid unused variables, imports, dependencies and files.
12. Avoid artificial generic helper classes.
13. Avoid unnecessary defensive programming.
14. Handle realistic errors properly.
15. Follow normal Dart and Flutter conventions.

Do not artificially change coding style to imitate a human or evade AI detection.

The priority is genuine code quality, consistency, maintainability and my ability to explain the implementation.

Do not generate unnecessary files just to make the project appear more sophisticated.

---

# 15. TESTING

Write meaningful tests for the important functionality.

At minimum, test:

- Loading notices.
- Successful notice fetch.
- Empty notice response.
- Failed notice fetch.
- Unread filtering.
- Successful individual mark-as-read.
- Failed individual mark-as-read and rollback.
- Successful mark-all-read.
- Failed mark-all-read and rollback.
- Unread count calculation.
- Duplicate operation protection.
- Local persistence.
- Retry behavior.

Use unit tests for repository and state-management logic.

Use widget tests for important UI interactions where appropriate.

Do not write tests that only verify trivial implementation details.

Run the tests and fix failures.

---

# 16. DEVELOPMENT WORKFLOW

Do not generate the entire application in one massive operation.

Work incrementally and inspect existing files before changing them.

Follow these stages:

Stage 1: Project inspection and dependency configuration.

Stage 2: Theme and localization setup.

Stage 3: Notice model and JSON data.

Stage 4: Mock API implementation.

Stage 5: Domain repository contract and data repository.

Stage 6: Riverpod state management.

Stage 7: Notice list and expandable cards.

Stage 8: Optimistic updates and rollback.

Stage 9: Local persistence.

Stage 10: Loading, empty and error states.

Stage 11: Pull-to-refresh and debug failure controls.

Stage 12: Testing, bug fixing and final polish.

Stage 13: README, Git commits, screenshots and recording.

After completing each stage:

- Explain what was implemented.
- List the files created or modified.
- Explain important technical decisions.
- Run relevant tests.
- Format the code.
- Fix any issues before continuing.
- Identify anything that remains incomplete.

Do not rewrite working components without a clear reason.

Do not silently remove existing functionality.

If an architectural change becomes necessary, explain why before making it.

---

# 17. GIT REQUIREMENTS

The assessment requires at least three meaningful Git commits.

Use separate commits for meaningful development milestones.

For example:

1. Initial project setup and architecture.
2. Mock API, repository and persistence.
3. Notice UI and state management.
4. Error handling, testing and final improvements.

Do not create meaningless commits just to satisfy the number.

Do not rewrite Git history or force-push unless explicitly requested.

Do not include unnecessary generated files, build outputs, local configuration or temporary files in Git.

---

# 18. README AND AI USAGE LOG

Create a complete README.md.

Include:

- Project overview.
- Application features.
- Technology stack.
- Project architecture.
- Installation instructions.
- How to run the application.
- How to execute code generation.
- How to run tests.
- How to demonstrate loading, empty and error states.
- Important implementation decisions.
- Features completed.
- Features intentionally omitted.
- Known limitations.
- What could be improved with more time.

The assessment explicitly requires an AI usage log containing all prompts one by one.

Create a separate AI_USAGE_LOG.md file.

Maintain an accurate chronological record of the actual prompts used during development.

Do not invent prompts or claim that a tool performed work it did not perform.

Reference the AI usage log in the README.

---

# 19. FINAL DELIVERABLES

Before considering the project complete, ensure that it contains:

1. Complete runnable Flutter application.
2. Required project architecture.
3. All core notice functionality.
4. Working optimistic updates and rollback.
5. Persistent read status.
6. English and Bangla localization.
7. Light and dark themes.
8. Loading, empty and error states.
9. Working mock API.
10. Deterministic debug failure controls.
11. Meaningful automated tests.
12. Clean flutter analyze output.
13. Properly formatted Dart code.
14. README.md.
15. AI_USAGE_LOG.md.
16. At least three meaningful Git commits.
17. Screenshots of the required states on one phone.
18. A 30-second screen recording demonstrating the application.

Do not mark a deliverable complete unless it has actually been implemented and verified.

---

# 20. HOW TO START

Start by doing the following:

1. Read and analyze the complete attached Assessment Brief PDF.
2. Inspect the existing project directory.
3. Check the Flutter and Dart versions.
4. Inspect dependencies and existing code.
5. Identify missing requirements.
6. Prepare a concise implementation plan.
7. Identify potential technical problems or conflicts.
8. Recommend the implementation order.

Do not start generating all application files immediately.

First present your project inspection findings and implementation plan.

Wait for my approval before beginning implementation.

Remember: The goal is not simply to generate code. The goal is to build a complete, working application that follows the assessment requirements and that I can understand and confidently explain.
~~~~

## Prompt 2 ? Approval and staged implementation instructions (2026-12-08)

~~~~text
Approved. Proceed with the implementation.

Follow the implementation plan you proposed, using the attached Assessment Brief PDF as the primary reference.

A few instructions:

1. Start with project setup and dependency configuration.
2. If Flutter is unavailable, investigate possible SDK locations and environment configuration first. Do not pretend that Flutter commands or tests have succeeded.
3. If the SDK is genuinely unavailable, continue with the source-code implementation where possible and clearly identify what remains unverified.
4. Implement each stage incrementally. Do not generate everything in one massive operation.
5. Preserve the five original sample notices and add seven fictional notices.
6. Prioritize correct functionality, especially optimistic updates, rollback, persistence and error handling.
7. Keep the code simple, readable and maintainable. Avoid unnecessary abstractions and boilerplate.
8. After each stage, explain the changes and report the files modified.
9. Run available checks and tests. Fix problems before moving forward.
10. Maintain an accurate AI usage log containing the actual prompts used.
11. Do not create final Git commits until the corresponding work has been reviewed and verified.

Begin with Stage 1: project setup and dependency configuration.

Do not move to the next stage until Stage 1 is complete and you have explained the result.
~~~~


## Prompt 3 ? Stage 2 approval and requirements (2026-12-08)

~~~~text
Stage 1 is approved. Proceed to Stage 2: Theme and Localization Setup.

Requirements:

1. Implement a centralized theme system supporting light and dark modes.
2. Use the assessment's suggested color palette:
   - Primary: #0891B2
   - Light surface: #E6F6FA
   - Main text: #0F2530
   - Error: #E5484D
3. Define reusable colors, spacing, typography and component styles.
4. Configure Easy Localization for English and Bangla.
5. Create the necessary localization JSON files.
6. Ensure all UI text can be retrieved through localization rather than hardcoded strings.
7. Implement a simple and understandable language-switching mechanism.
8. Keep the architecture consistent with the agreed project structure.
9. Do not introduce unnecessary dependencies or abstractions.
10. Do not implement notice functionality at this stage.

After implementation:

- Run code formatting.
- Run flutter analyze.
- Verify localization configuration.
- Explain the files created and modified.
- Show examples of how other widgets will use the theme and localization.
- Report any remaining limitations.

Do not proceed to Stage 3 until I review and approve Stage 2.
~~~~


## Prompt 4 ? Stage 3 approval and requirements (2026-12-08)

~~~~text
Stage 2 is approved. Proceed to Stage 3: Notice Model and JSON Data.

Use the original Assessment Brief PDF as the source for the notice structure and sample data.

## 1. Notice model

Create a clean Notice model using Freezed and JSON serialization.

Each notice must contain:

- id
- category
- title_en
- title_bn
- body_en
- body_bn
- published_at
- is_read

Use appropriate Dart naming conventions while preserving the original JSON field names through serialization.

## 2. Sample JSON data

Create the mock notice JSON file inside:

assets/data/notices.json

Requirements:

- Include exactly 12 notices.
- Preserve the five original examples from the assessment PDF.
- Keep their original IDs, categories, titles, bodies, publication times and initial read statuses.
- Add seven additional fictional notices.
- Use both English and Bangla content.
- Maintain consistent JSON structure.
- Use unique IDs.
- Include a reasonable distribution of read and unread notices.
- Do not introduce real institutional information.

## 3. Model implementation

Implement:

- Freezed model.
- JSON serialization.
- fromJson and toJson support.
- Appropriate field types.
- Basic data validation where genuinely necessary.

Avoid unnecessary custom converters or complicated model logic.

## 4. Data access preparation

Create a small, focused data-loading mechanism for reading the JSON asset.

Do not implement the repository, mock API, persistence or Riverpod business logic yet. Those belong to later stages.

## 5. Testing

Write tests to verify:

- JSON asset loads successfully.
- Exactly 12 notices are present.
- All IDs are unique.
- Every required field exists.
- JSON deserialization works.
- Serialization preserves the original field names.
- The five original sample notices remain unchanged.

## 6. Code quality

Keep the code straightforward and maintainable.

Do not create unnecessary classes or abstractions.

Use meaningful names and follow normal Dart conventions.

## 7. Verification

Run:

- build_runner code generation.
- dart format.
- flutter analyze.
- Relevant unit tests.

Fix any issues before completing the stage.

At the end, report:

1. Files created and modified.
2. The final 12 notice IDs.
3. Initial read/unread distribution.
4. Test results.
5. Any limitations.

Do not start Stage 4 until I review and approve Stage 3.
~~~~


## Prompt 5 ? Stage 4 request (2026-12-09)

~~~~text
## Stage 4: Mock API, Repository and Local Persistence

Stage 3 is complete. Now implement the data and domain layers for the Notice 101 application.

Before making changes:
1. Inspect the existing project structure, Notice Freezed model, JSON asset loader, dependencies and tests.
2. Read the original Assessment Brief.pdf again, especially the Mock API and Keep the Read State sections.
3. Reuse the existing implementation wherever possible. Do not recreate working files unnecessarily.
4. Explain your proposed structure briefly before implementation.

### 1. Implement the domain layer

Create the necessary domain components under:

`lib/features/notices/domain/`

Include:
- A Notice entity or domain model that the presentation layer can use without importing the data layer.
- A repository interface defining the required operations.

The presentation layer must never import classes directly from the data layer.

If the existing Freezed model is a data-transfer object, map it to the domain model through a clear and simple mapper.

### 2. Implement the mock API

Create a fake in-memory API that behaves like the endpoints in the assessment brief.

Required operations:

- GET `/notices`
- GET `/notices?filter=unread`
- POST `/notices/{id}/read`
- POST `/notices/read-all`

Requirements:
- Load the initial 12 notices from the existing local JSON asset.
- Use an approximately 500 ms delay for normal requests.
- Keep read flags in memory inside the mock API.
- After a successful read operation, subsequent GET requests must return the updated state.
- Support filtering unread notices.
- Return response data in the structure specified in the assessment brief.
- Do not use a real server or API key.

Use a plain fake API class or the existing Dio setup. Keep the implementation easy to understand and test.

### 3. Add one-time failure simulation

The assessment requires a small debug switch that makes the next load or save operation fail once.

Implement a simple, deterministic mechanism for:
- Failing the next load request.
- Failing the next save request.

After the selected failure occurs, automatically reset that failure flag. The following request should work normally.

Do not introduce random failures.

Keep this mechanism separate from the UI. We will connect it to a debug control later.

### 4. Implement local persistence

Use a lightweight local storage solution such as shared_preferences.

Requirements:
- Persist read/unread flags by notice ID.
- Restore saved read states when the app starts again.
- Apply locally saved read states to the notices returned by the mock API.
- Do not overwrite saved local read states with the original JSON values during initialization.
- Keep the implementation small and avoid unnecessary storage abstractions.

The mock API should maintain its in-memory state during the current app session. Local storage should preserve the read state across app restarts.

### 5. Implement the repository

Implement the repository using the domain interface.

It should coordinate:
- Fetching notices from the mock API.
- Applying locally persisted read states.
- Marking one notice as read.
- Marking all notices as read.
- Saving successful read-state changes locally.
- Returning meaningful errors to the caller.

Do not implement optimistic UI updates or rollback in this stage. Those belong to the application state-management and UI stages.

### 6. Riverpod integration

Add the minimum Riverpod providers needed to expose the repository and its dependencies.

Follow the existing project conventions and use the required Riverpod code-generation approach where appropriate.

Do not implement the notice-list screen or its UI state yet.

### 7. Tests

Write focused unit tests covering:

- Initial notice loading.
- Unread filtering.
- Marking one notice as read.
- Marking all notices as read.
- Updated read states appearing in subsequent GET requests.
- One-time load failure and successful retry.
- One-time save failure and successful retry.
- Persistence of read states after repository reinitialization.
- Local saved states taking precedence over the original JSON read flags.

Use temporary or isolated storage in tests so test results do not depend on previous runs.

### 8. Quality checks

Run:
- Code generation, if needed.
- `dart format .`
- `flutter analyze`
- `flutter test`

Fix issues caused by this stage. Do not claim a check passed unless you actually ran it.

### Scope restrictions

Do not implement:
- Notice list UI.
- All/Unread filter chips.
- Expanded notice cards.
- Optimistic updates or rollback.
- Pull-to-refresh.
- Loading, empty or error UI.
- Localization changes.

Those will be implemented in later stages.

### Completion report

When finished, report:
1. Files created or modified.
2. The resulting data flow from JSON to repository.
3. How read-state persistence works.
4. How the one-time failure simulation works.
5. Tests executed and their actual results.
6. Any limitations or decisions that need my review.

Update `AI_USAGE_LOG.md` with the actual prompt used.

**Stop after Stage 4 and wait for my review. Do not begin Stage 5 automatically.**
~~~~


## Prompt 6 ? Stage 5 request (2026-12-09)

~~~~text
## Stage 5: Notice List State Management

Stage 4 is approved. Implement the application state-management layer for Notice 101 using the existing Riverpod setup and domain repository.

Before implementation:

1. Inspect the existing providers, repository interface, domain Notice entity and tests.
2. Review the original Assessment Brief.pdf, especially optimistic updates, rollback, double-tap protection and filtering.
3. Briefly explain the proposed state structure before making changes.
4. Reuse existing code. Do not recreate working components unnecessarily.

### 1. Create the notice list controller

Implement a Riverpod controller/notifier that manages the notice list.

It must support:

- Initial notice loading.
- All and Unread filters.
- Pull-to-refresh support through a refresh method.
- Marking one notice as read.
- Marking all notices as read.
- Tracking the unread count.
- Handling loading and fetch errors.
- Retaining the current filter when refreshing.

Use the existing domain repository interface. The controller must not import data-layer classes.

### 2. Optimistic mark-as-read

When a user opens an unread notice:

- Immediately update its state to read.
- Immediately decrease the unread count.
- Send the save request through the repository.
- If saving succeeds, retain the updated state.
- If saving fails, restore the previous state and unread count.

Do not wait for the API response before updating the state.

### 3. Optimistic Mark All Read

Implement the same behavior for Mark all read:

- Immediately mark all notices as read.
- Immediately update the unread count to zero.
- Send the repository request.
- If it fails, restore the previous notice states and count.

### 4. Double-tap and concurrent-operation protection

Prevent duplicate operations:

- Do not submit multiple mark-as-read requests for the same notice while one is pending.
- Do not submit multiple Mark all read requests simultaneously.
- Handle interactions between a pending individual read and Mark all read safely.
- Avoid stale rollback operations overwriting newer state.

Keep the implementation straightforward. Do not add unnecessary abstractions.

### 5. Failed-save retry support

The UI will later need to show a snackbar with a Retry action after a failed save.

Expose a clean controller method or result that allows the UI to retry the failed operation.

The retry must:

- Perform the appropriate repository operation again.
- Avoid duplicate submissions.
- Update the state correctly if the retry succeeds.
- Preserve the rolled-back state if it fails again.

Do not implement the snackbar in this stage.

### 6. State and filter behavior

- All shows every notice.
- Unread shows only notices where `isRead` is false.
- The unread count should represent all unread notices, not only the currently visible filtered list.
- Switching filters must not reset notice states.
- Marking a notice read while the Unread filter is active should remove it from the visible list immediately.
- If no unread notices remain, the state should allow the UI to display the friendly empty state later.

### 7. Tests

Add focused controller/provider tests covering:

1. Initial loading.
2. All filter.
3. Unread filter.
4. Correct unread count.
5. Optimistic individual read update.
6. Rollback after individual save failure.
7. Optimistic Mark all read.
8. Rollback after Mark all read failure.
9. Successful retry.
10. Failed retry.
11. Double-tap protection.
12. Switching filters without losing state.
13. Refresh while preserving the selected filter.
14. Handling fetch errors and retrying.

Use fake repositories or controlled test doubles where appropriate. Avoid real 500 ms delays in tests.

### 8. Scope restrictions

Do not implement:

- Notice list UI.
- Notice cards or expanded card layout.
- Snackbar or dialogs.
- Pull-to-refresh UI.
- Loading skeletons.
- Empty or error screens.
- Category filter chips.
- Swipe gestures.

Those belong to later UI stages.

### 9. Quality checks

Run:

- Code generation, if required.
- `dart format .`
- `flutter analyze`
- `flutter test`

Update `AI_USAGE_LOG.md` with the actual prompt used.

### Completion report

Report:

1. Files created or modified.
2. How the controller manages state.
3. How optimistic updates and rollback work.
4. How failed-save retry is exposed to the UI.
5. How duplicate and concurrent operations are prevented.
6. Tests executed and actual results.
7. Any limitations or decisions requiring review.

Stop after Stage 5 and wait for my review. Do not start UI implementation automatically.
~~~~


## Prompt 7 - Stage 6 request (2026-12-10)

~~~~text
## Stage 6: Notice Board Main UI

Stages 1–5 are complete and approved. Now implement the main Notice 101 screen using the existing Riverpod controller, domain entities, theme and localization setup.

Before implementation:
1. Inspect the existing app shell, themes, translations, controller, state and tests.
2. Review all four pages of the original Assessment Brief.pdf, including its wireframes.
3. Explain the proposed widget structure briefly.
4. Reuse existing code and follow the current architecture.

### 1. Main notice screen

Build a single-screen notice board.

The screen should include:
- App title: Notice 101.
- Language switcher.
- Light/dark theme switcher.
- All and Unread filter chips.
- Unread count badge.
- Mark all read action.
- Scrollable notice list.

Follow the original assessment's calm, clear and scannable design direction and suggested colors:
- Primary: #0891B2
- Light background: #E6F6FA
- Dark text: #0F2530
- Error: #E5484D

Use the centralized theme and spacing values. Do not introduce arbitrary colors or spacing values throughout widgets.

### 2. Notice cards

Each card should display:
- Notice title in the currently selected language.
- Category.
- Published time.
- Clear unread indicator.
- Full notice body when expanded.

Interaction:
- Tapping a collapsed notice expands it in place.
- Tapping an expanded notice collapses it.
- Opening an unread notice calls the existing controller to mark it read.
- The unread indicator and count update immediately through the controller.
- Do not navigate to a separate detail screen.

Unread notices must be distinguishable without relying on color alone. Use an appropriate combination of a dot, label, typography or other visual indicator.

Read notices should appear visually quieter than unread notices.

### 3. Mark all read

Connect the Mark all read action to the existing controller.

- Hide or disable the action when there are no unread notices.
- Show a confirmation only if the interaction genuinely needs one; do not add unnecessary dialogs.
- Handle the controller's operation result correctly.

### 4. Save failure and Retry

When an individual or bulk save fails:
- Show a friendly localized snackbar.
- Provide a Retry action.
- Call the controller's existing `retryFailedOperation()` method.
- Show an appropriate result if retry fails again.
- Do not display raw exception messages.

Do not duplicate optimistic update or rollback logic in the widgets. The controller remains responsible for it.

### 5. Loading, empty and error states

Implement:
- Skeleton placeholders during initial loading.
- A friendly empty state when there are no notices.
- For the Unread filter with no unread notices, display: "You're all caught up" (and a natural Bangla translation).
- A friendly error state with a Retry action when loading fails.

Keep the skeleton layout visually similar to the final notice cards.

### 6. Pull to refresh

Implement pull-to-refresh using the existing controller refresh method.

- Show the refresh indicator.
- Preserve the currently selected filter.
- Do not lose notice state during refresh.
- Handle refresh errors gracefully.

### 7. Localization and theme

All user-visible strings must use easy_localization.

Provide English and natural Bangla translations for:
- Screen title.
- Filters.
- Unread count.
- Mark all read.
- Notice category labels.
- Read/unread indicators.
- Loading, empty and error messages.
- Retry.
- Save failure and success messages.
- Any accessibility labels added.

Both light and dark themes must look intentional and readable.

### 8. Architecture and code quality

- Keep screens and widgets in the presentation layer.
- Do not import data-layer classes into presentation.
- Keep reusable widgets small and focused.
- Avoid unnecessary abstraction and excessive comments.
- Use the existing state/controller rather than creating duplicate UI business logic.
- Preserve the existing app configuration and routing unless a change is necessary.

### 9. Tests

Add widget tests for:
1. Main screen rendering.
2. All and Unread filter switching.
3. Unread count display.
4. Expanding and collapsing a notice.
5. Opening an unread notice.
6. Mark all read.
7. Friendly empty state for Unread.
8. Initial loading skeleton.
9. Fetch error and Retry.
10. Save failure snackbar and Retry action.
11. English/Bangla display.
12. Light/dark theme rendering.

Use provider overrides or fake repositories where appropriate. Avoid real delays.

### 10. Quality checks

Run:
- Code generation if required.
- `dart format .`
- `flutter analyze`
- `flutter test`

Update `AI_USAGE_LOG.md` with the actual prompt used.

### Scope restrictions

Do not implement optional bonus features yet:
- Category filter chips.
- Swipe gestures.
- Attachment chips.

Do not add unrelated screens or features.

### Completion report

Report:
1. Files created or modified.
2. Main widget structure.
3. Implemented interactions and states.
4. Localization and theme coverage.
5. Widget tests and actual results.
6. Analyzer and formatting results.
7. Any limitations or design decisions requiring review.

Stop after Stage 6 and wait for my review. Do not begin bonus features or later stages automatically.
~~~~


## Prompt 8 - Stage 7 request (2026-12-10)

~~~~text
## Stage 7: Debug Controls, Visual Verification and Delivery Preparation

Stages 1–6 are complete and approved. Now prepare the application for final assessment and verify all required states.

Before implementation:
1. Inspect the complete project and current Git status.
2. Read the original Assessment Brief.pdf, especially the States, Deliverables and Mock API sections.
3. Review the existing failure switches in `MockNoticeApi` and the current UI states.
4. Identify what is already implemented and what is still missing. Do not duplicate existing functionality.

### 1. Add accessible debug controls

The assessment requires deterministic ways to demonstrate loading, empty, error and save-failure states.

Connect the existing one-time failure switches to simple debug controls.

Provide a small, clearly labelled debug section that allows the tester to:

- Fail the next load request once.
- Fail the next save request once.
- Trigger a 5-second loading delay for the next load.
- Display an empty notice response for testing the empty state.

Requirements:
- Keep debug functionality separate from normal notice interactions.
- Do not introduce random failures.
- Reset one-time switches after they are used.
- Make it clear when a debug option is enabled.
- Do not permanently modify the original 12 notices.
- Keep the normal application experience clean. The debug section can be collapsible or otherwise unobtrusive.
- Add English and Bangla translations for all debug labels and messages.

If the existing API architecture needs a small extension to support the empty response or one-time delay, implement it without breaking the repository contract.

### 2. Verify required application states

Demonstrate each state using the debug controls:

**Loading**
- Trigger a 5-second delay.
- Verify skeleton placeholders remain visible during the delay.
- Confirm the notice list appears after loading completes.

**Empty**
- Trigger an empty response.
- Verify the empty-state message and layout.
- Verify the Unread filter's "You're all caught up" state separately.

**Fetch error**
- Fail the next load request.
- Verify the friendly error state and Retry action.
- Retry and confirm the notice list loads successfully.

**Save failure**
- Fail the next individual save.
- Open an unread notice.
- Verify optimistic update, rollback and Retry.
- Repeat for Mark all read.

### 3. Verify persistence

Test the following:
1. Mark one notice as read.
2. Restart the application.
3. Confirm its read state remains unchanged.
4. Confirm the unread count is correct.
5. Repeat with Mark all read.

Do not rely only on unit tests for this check.

### 4. Verify both languages and themes

Inspect the actual screen in:
- English, light theme.
- English, dark theme.
- Bangla, light theme.
- Bangla, dark theme.

Check for:
- Text overflow.
- Incorrect Bangla rendering.
- Poor contrast.
- Misaligned cards or controls.
- Incorrect unread indicators.
- Snackbar placement and readability.
- Skeleton layout consistency.

Fix any visible issues you find.

### 5. README and AI usage log

Review and complete the README.

It must include:
- Project overview.
- Features.
- Technology stack.
- Setup and run instructions.
- Architecture and folder structure.
- Key implementation decisions.
- What was intentionally left out.
- What could be improved with more time.
- How to run tests.

Ensure the AI usage log contains the actual prompts used in each stage, in order. Do not replace the original prompts with summaries.

### 6. Git requirements

Inspect the Git repository and commit history.

The assessment requires at least three meaningful commits.

If the repository does not yet have three meaningful commits:
- Create appropriate commits for the completed work.
- Use clear commit messages.
- Do not squash or rewrite existing commits unnecessarily.
- Do not commit generated caches, temporary files or build artifacts.

Do not claim that the repository is ready if it has no Git history or the required commits are missing.

### 7. Screenshots and recording

Prepare screenshots of the required screens and states on one phone-sized device or emulator.

Include:
- Normal notice list.
- Expanded notice.
- Save failure and rollback.
- Loading skeleton.
- Empty state.
- Fetch error.
- Unread caught-up state.
- English and Bangla appearance.
- Light and dark themes.

Also prepare a screen recording of approximately 30 seconds demonstrating the main interactions.

Save actual screenshots and recording in a clearly named project folder. Do not generate placeholder screenshots or claim a recording exists if it was not captured.

### 8. Final quality checks

Run in the actual project workspace:
- `dart format .`
- `flutter analyze`
- `flutter test`

If the SDK permission issue still prevents execution:
- Explain the exact issue.
- Do not claim the original workspace passed.
- Report any checks performed in a temporary copy separately.

### Scope restrictions

Do not implement optional bonus features such as category filters, swipe gestures or attachment chips unless all required functionality and verification are complete.

Do not introduce unrelated features or redesign the application unnecessarily.

### Completion report

Report:
1. Debug controls implemented.
2. Results of each state demonstration.
3. Persistence verification.
4. Language and theme verification.
5. README and AI log status.
6. Git commit history.
7. Screenshot and recording file locations.
8. Actual formatting, analyzer and test results.
9. Remaining limitations.

Stop after Stage 7 and wait for my review.
~~~~
