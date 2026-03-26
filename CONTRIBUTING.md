# Contributing to OpsPilot

Thank you for your interest in contributing to OpsPilot! This document outlines the process for reporting issues, requesting features, and submitting pull requests.

## Code of Conduct

We are committed to providing a welcoming and inclusive environment. Please be respectful to all contributors and maintain professional communication.

## Getting Started

### Prerequisites
- Flutter 3.16+ ([install here](https://flutter.dev/docs/get-started/install))
- Dart 3.0+ (included with Flutter)
- Git
- VS Code or Android Studio with Flutter extension

### Development Setup

```bash
# Clone the repository
git clone https://github.com/yourusername/OpsPilot.git
cd OpsPilot

# Install dependencies
flutter pub get

# Check for issues before starting
flutter analyze
flutter format lib/

# Run the app
flutter run
```

## Development Workflow

### 1. Create a Feature Branch
```bash
git checkout -b feature/your-feature-name
# or for bug fixes:
git checkout -b fix/bug-description
```

### 2. Write Your Code
- Follow Dart/Flutter style guidelines
- Run `dart format lib/` before committing
- Add comments for complex logic
- Keep functions small and focused

### 3. Test Your Changes
```bash
# Analyze code
flutter analyze

# Format code
dart format lib/

# Run tests (when available)
flutter test
```

### 4. Commit with Semantic Messages
```bash
# Format: type(scope): description
git commit -m "feat(jobs): add photo attachment editing

- Allow workers to crop photos before upload
- Add image editor widget with undo/redo
- Support JPG and PNG formats
- Add tests for image validation"
```

**Commit Types:**
- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `style:` Code style formatting (no logic change)
- `refactor:` Code restructuring (no feature change)
- `test:` Test additions/modifications
- `chore:` Dependency updates, config changes

### 5. Push and Create Pull Request
```bash
git push origin feature/your-feature-name
```

Then on GitHub:
1. Open a Pull Request
2. Describe what you changed and why
3. Reference any related issues (#123)
4. Wait for code review

## Pull Request Guidelines

### PR Title Format
- Use the same semantic format: `feat(scope): description`
- Be concise but descriptive
- Example: `feat(dashboard): add filter by priority`

### PR Description Template
```markdown
## Description
Brief description of what this PR does

## Motivation & Context
Why did you make these changes? Links to related issues:
- Fixes #123
- Relates to #456

## Testing
How did you test these changes?
- [ ] New unit tests
- [ ] Widget tests on mobile
- [ ] Widget tests on tablet
- [ ] Widget tests on web
- [ ] Manual testing

## Screenshots (if applicable)
[Add screenshots of UI changes]

## Checklist
- [ ] Code follows style guidelines
- [ ] `flutter analyze` passes
- [ ] `dart format` applied
- [ ] Comments added for complex logic
- [ ] No breaking changes
- [ ] Documentation updated
```

## Code Style Guide

### Dart/Flutter Conventions
```dart
// Class names: PascalCase
class JobDetailPage extends ConsumerStatefulWidget {
  // ...
}

// Method/variable names: camelCase
void updateJobStatus(JobStatus newStatus) {
  // ...
}

// Constants: camelCase with const prefix
const double defaultPadding = 16.0;

// Private members: _camelCase
final String _userEmail;

// Imports: organized alphabetically, grouped by source
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/constants.dart';
```

### Best Practices
- [Effective Dart](https://dart.dev/guides/effective-dart)
- [Flutter style guide](https://flutter.dev/docs/reference/style-guide)
- Use `final` instead of `var` when possible
- Use `const` constructors for const values
- Avoid `late` unless necessary
- Prefer `const SizedBox.shrink()` over `Container()`

## Project Structure

The project uses a feature-based structure:

```
lib/
├── config/              # App-wide configuration
├── core/                # Reusable utilities & widgets
├── shared/              # Shared models & providers
└── features/            # Feature modules (auth, jobs, etc)
    └── [feature]/
        └── presentation/
            ├── pages/   # Full pages
            ├── widgets/ # Reusable widgets
            └── providers/ # State management
```

When adding new features:
1. Create a new folder under `features/`
2. Follow the presentation structure
3. Add models to `shared/models/` if used across features
4. Add providers to `shared/providers/` if global

## Testing Requirements

### Unit Tests
- Test validation logic (email, password, status transitions)
- Test utility functions
- Mock external dependencies

```dart
test('email validation accepts valid emails', () {
  expect(validateEmail('user@example.com'), isTrue);
  expect(validateEmail('invalid.email'), isFalse);
});
```

### Widget Tests
- Test UI components in isolation
- Test user interactions
- Test responsive layouts

```dart
testWidgets('JobCard displays priority color', (WidgetTester tester) async {
  await tester.pumpWidget(
    JobCard(job: testJob),
  );
  expect(find.byIcon(Icons.check), findsWidgets);
});
```

### Integration Tests
- Test complete user flows
- Test navigation
- Test offline/online switching

```dart
testWidgets('user can login and view job', (WidgetTester tester) async {
  // Write integration test
});
```

### Running Tests
```bash
# All tests
flutter test

# Specific test file
flutter test test/features/auth/login_test.dart

# With coverage
flutter test --coverage
```

## Documentation

### Code Documentation
- Add dartdoc comments to public APIs
- Use `///` for public members
- Include examples in documentation

```dart
/// Validates an email address against RFC 5322 standard.
///
/// Returns true if the email is valid, false otherwise.
///
/// Example:
/// ```dart
/// bool isValid = validateEmail('user@example.com');
/// assert(isValid);
/// ```
bool validateEmail(String email) {
  // ...
}
```

### README Updates
- Update README.md when adding major features
- Keep the feature list current
- Document any new dependencies or setup steps

## Performance Considerations

- Use `const` constructors in ListView/GridView items
- Avoid rebuilds with `RepaintBoundary` for expensive widgets
- Profile with Flutter DevTools before optimizing
- Consider using `const` operators mindfully

## Security Considerations

- Don't commit API keys or secrets (.env files)
- Use secure_storage for sensitive data
- Validate all user inputs
- Follow Firebase security rules
- Don't log sensitive information (PII)

## Issue Reporting

### Bug Reports
Include:
- Device type and OS version
- Flutter version (`flutter --version`)
- Detailed steps to reproduce
- Expected vs actual behavior
- Error logs

### Feature Requests
Include:
- Motivation and use case
- Proposed behavior
- Any alternative approaches
- Wireframes/mockups (optional)

## Release Process

1. Update version in `pubspec.yaml`
2. Update `CHANGELOG.md` with changes
3. Tag release: `git tag v1.0.0`
4. Build release: `flutter build apk --release`
5. Create GitHub release with notes

## Questions?

- Open an issue for bugs/features
- Use GitHub Discussions for questions
- Check existing issues/PRs first
- Email: support@opspilot.de

## Recognition

Contributors will be:
- Added to CONTRIBUTORS.md
- Mentioned in release notes
- Thanked in the project description

Thank you for contributing to OpsPilot! 🎉
