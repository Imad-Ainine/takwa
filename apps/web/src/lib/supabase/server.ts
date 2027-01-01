import { createServerClient } from '@supabase/ssr';
import { cookies } from 'next/headers';

/**
 * Supabase client for use in Server Components, Server Actions, and Route
 * Handlers. Must be created fresh per request (it closes over that
 * request's cookies) — never module-level singleton this.
 *
 * REQUIREMENT: Both env vars must be set. This client has no fallback URL
 * to prevent accidentally connecting to a live database during local
 * development or misconfigured deployments.
 */
export async function createClient() {
	const cookieStore = await cookies();

	const url =
		process.env.NEXT_PUBLIC_SUPABASE_URL ||
		process.env.SUPABASE_URL ||
		null;
	const anonKey =
		process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ||
		process.env.SUPABASE_ANON_KEY ||
		null;

	if (!url || !anonKey) {
		throw new Error(
			'Supabase client configuration missing: ' +
			'NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY ' +
			'must be set in your environment (.env.local or Netlify dashboard). ' +
			'See .env.local.example for the required variables.'
		);
	}

	return createServerClient(
		url,
		anonKey,
		{
			cookies: {
				getAll() {
					return cookieStore.getAll();
				},
				setAll(cookiesToSet) {
					try {
						cookiesToSet.forEach(({ name, value, options }) =>
							cookieStore.set(name, value, options)
						);
					} catch {
						// Called from a Server Component render, which can't set
						// cookies — safe to ignore as long as proxy.ts is refreshing
						// the session on every request (see src/proxy.ts).
					}
				},
			},
		}
	);
}
