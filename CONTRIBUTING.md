# Contributing to Takwa

Thank you for your interest in contributing to Takwa! This guide will help you get started.

## Getting Started

### Prerequisites

- **Flutter SDK** (3.x stable) - [Install guide](https://docs.flutter.dev/get-started/install)
- **Node.js** (18+) - [Download](https://nodejs.org/)
- **Melos** - For Flutter package management: `dart pub global activate melos`

### Setup

```bash
# 1. Clone the repository
git clone https://github.com/Imad-Ainine/takwa.git
cd takwa

# 2. Bootstrap all Flutter packages
npm run mobile:bootstrap

# 3. Copy and fill in environment variables (mobile)
cp apps/mobile/.env.example apps/mobile/.env
# Edit apps/mobile/.env with your Supabase credentials

# 4. Copy and fill in environment variables (web)
cp apps/web/.env.local.example apps/web/.env.local
# Edit apps/web/.env.local with your Supabase credentials
```

## Running the Apps

| App | Command |
|-----|---------|
| **Mobile** | `cd apps/mobile && flutter run` |
| **Web** | `npm run web:dev` |

## Project Structure

```
takwa/
├── apps/
│   ├── mobile/          # Flutter mobile application
│   └── web/             # Next.js web application
├── packages/
│   ├── takwa_core/      # Shared domain logic (points, enums)
│   └── takwa_ui/        # Shared design system components
├── docs/
│   ├── specs/           # Feature specifications
│   └── ios-testflight-setup.md
└── .github/workflows/   # CI/CD pipelines
```

## Code Quality

### Before Committing

The repository uses lint-staged to run ESLint on staged web files automatically. For Flutter code:

```bash
cd apps/mobile
flutter analyze
flutter test
```

### TypeScript Type Checking (Web)

```bash
cd apps/web
npm run type-check
```

## Testing

### Web Tests

```bash
cd takwa
npm test --workspace=@takwa/web
```

### Mobile Tests

```bash
cd takwa
npm run test
# Or for mobile specifically:
cd apps/mobile
flutter test
```

## Feature Development

### Reading Specifications

Before implementing a new feature, check `docs/specs/` for existing specifications. Each feature spec follows the EARS format (Example, Attack, Refinement, Sentence) and includes:

- **Status**: Implemented, Not implemented, or Roadmap
- **Context**: Background and current state
- **Goals**: What the feature should accomplish
- **Functional Requirements**: Specific behaviors (R1, R2, etc.)
- **Non-goals**: What's explicitly out of scope

### Adding Tests

When adding new features, please include tests:

- **Mobile**: Add tests in `apps/mobile/test/` mirroring the `lib/` structure
- **Web**: Add tests in `apps/web/src/` with `.test.ts` or `.test.tsx` extension

Currently tested areas:
- Core database operations (daily records, achievements, sadaqah)
- Notification system (adhan triggers, overlays)
- Payment processing (Freemius, Chargily)
- Supabase sync and authentication

Untested areas needing coverage:
- Checklist/hisab UI
- Statistics calculations
- Settings screens
- Auth flow
- Many feature screens

## Pull Request Process

1. **Create a branch** from `main`:
   ```bash
   git checkout -b feat/your-feature-name
   ```

2. **Make your changes** and commit with clear messages:
   ```bash
   git commit -m "feat: add your feature"
   git commit -m "fix: resolve issue"
   git commit -m "docs: update documentation"
   git commit -m "test: add tests for feature"
   ```

3. **Push and create a PR**:
   ```bash
   git push origin feat/your-feature-name
   ```
   Then create a pull request on GitHub.

4. **Wait for review** - CI will run automatically on your PR.

## Coding Standards

### Dart/Flutter

- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use `flutter analyze` before committing
- Write tests for new functionality
- Document public APIs with doc comments

### TypeScript/React

- Follow the existing code style (ESLint configured)
- Use TypeScript strictly (no `any` without justification)
- Write tests for new functionality
- Document public functions with JSDoc

## Environment Variables

### Mobile App (`apps/mobile/.env`)

```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_WEB_CLIENT_ID=your-web-client-id
SUPABASE_IOS_CLIENT_ID=your-ios-client-id
SENTRY_DSN=your-sentry-dsn (optional)
```

### Web App (`apps/web/.env.local`)

```
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

See `.env.example` or `.env.local.example` files for templates.

## Questions?

- Check existing issues and PRs on GitHub
- Review feature specs in `docs/specs/`
- Look at the README for project overview

## License

By contributing to Takwa, you agree that your contributions will be licensed under the MIT License.
