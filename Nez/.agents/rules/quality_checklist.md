# Nez Project Quality Checklist

**Enforce this strict pre-flight checklist before presenting any code changes or committing to the Nez repository:**

1. **Verify External API Constraints (e.g., AI Models):**
   - NEVER guess or assume model names for third-party APIs (like NVIDIA NIM, OpenAI, Groq).
   - ALWAYS verify that the exact model string exists in the API provider's documentation or via a `curl` test before pushing.
   
2. **Verify Router Fallbacks:**
   - If a route or initial location is deleted, ensure that the application's root `/` path is explicitly mapped to a fallback or loading `Scaffold` so the router does not crash with a `GoException: no routes for location: /`.
   
3. **Typography & Styling:**
   - NEVER guess `NezTextStyle` definitions. Check `lib/core/theme/nez_typography.dart` to verify exact member availability (e.g., use `displayMedium` or `body` instead of guessing `h3`).

4. **Verify Object Equality for Providers:**
   - When relying on Riverpod `family` providers for caching or invalidation (like `analysisProvider`), verify that the parameter object (e.g., `ApiArticle`) overrides `==` and `hashCode`. Without this, `ref.invalidate()` will silently fail to trigger a refresh.

5. **Test the Happy and Unhappy Path:**
   - Did I handle the loading state?
   - Did I handle the timeout/error state gracefully?
   - Have I confirmed that the fix doesn't introduce a side-effect (like a 502 loop)?
