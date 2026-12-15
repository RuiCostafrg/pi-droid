import { fileURLToPath } from 'node:url';
import { defineConfig } from 'vitest/config';

const piAiCompat = fileURLToPath(new URL('./tests/support/pi-ai-compat.ts', import.meta.url));

export default defineConfig({
  plugins: [
    {
      // Only the test harness needs the shim; our own imports keep the real package.
      name: 'pi-test-harness-pi-ai-compat',
      enforce: 'pre',
      resolveId(source, importer) {
        if (source === '@earendil-works/pi-ai' && importer?.includes('/@marcfargas/pi-test-harness/')) {
          return piAiCompat;
        }
        return null;
      },
    },
  ],
  test: {
    include: ['tests/**/*.test.ts'],
    server: { deps: { inline: ['@marcfargas/pi-test-harness'] } },
  },
});
