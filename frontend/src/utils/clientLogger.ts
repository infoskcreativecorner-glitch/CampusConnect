const SENSITIVE_KEY_PATTERN = /(password|token|secret|authorization|bearer)/i;

function redactObject(payload: unknown): unknown {
  if (!payload || typeof payload !== 'object') return payload;
  if (Array.isArray(payload)) return payload.map(redactObject);

  const sanitized: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(payload)) {
    sanitized[key] = SENSITIVE_KEY_PATTERN.test(key) ? '***REDACTED***' : redactObject(value);
  }
  return sanitized;
}

/**
 * Centralized client logger with sensitive-field redaction.
 */
export const clientLogger = {
  info(scope: string, message: string, meta?: unknown) {
    if (import.meta.env.DEV) {
      console.info(`[${scope}] ${message}`, meta ? redactObject(meta) : '');
    }
  },
  warn(scope: string, message: string, meta?: unknown) {
    if (import.meta.env.DEV) {
      console.warn(`[${scope}] ${message}`, meta ? redactObject(meta) : '');
    }
  },
  error(scope: string, message: string, error?: unknown) {
    console.error(`[${scope}] ${message}`, error instanceof Error ? error.message : redactObject(error));
  },
};
