const API_BASE_URL =
  import.meta.env.VITE_API_BASE_URL ?? 'https://localhost:7001/api/v1';

/**
 * Resolves a backend-relative media path (e.g. /api/v1/students/photos/...)
 * to a full origin URL that <img> tags can load cleanly in dev and production.
 */
export function resolveMediaUrl(path?: string | null): string | null {
  if (!path) return null;
  if (/^(https?:|blob:|data:)/i.test(path)) return path;

  try {
    const origin = new URL(API_BASE_URL, window.location.origin).origin;
    const normalized = path.startsWith('/') ? path : `/${path}`;
    return `${origin}${normalized}`;
  } catch {
    return path;
  }
}
