# Testing Rules

> [!CRITICAL]
> **NEVER USE THE REMOTE DATABASE IN TESTS.**

## Rules
1. **Isolation**: E2E tests must NEVER import `AppModule` directly if it contains production database configuration.
2. **In-Memory Database**: Always use `sqlite` with `:memory:` database for E2E tests involving TypeORM.
3. **Mocking**: Unit tests must mock all external dependencies (database, APIs, etc.).
4. **CI/CD**: Ensure the CI environment does not have access to production credentials.

## Configuration Pattern
Use the following pattern in E2E tests to ensure isolation:

```typescript
const moduleFixture: TestingModule = await Test.createTestingModule({
  imports: [
    TypeOrmModule.forRoot({
      type: 'sqlite',
      database: ':memory:',
      entities: [YourEntity],
      synchronize: true,
    }),
    YourFeatureModule, // Import specific feature module, NOT AppModule
  ],
}).compile();
```
