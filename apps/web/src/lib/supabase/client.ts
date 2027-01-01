import { createBrowserClient } from '@supabase/ssr';

/**
 * Supabase client for use in Client Components. Reads the same
 * NEXT_PUBLIC_SUPABASE_URL / NEXT_PUBLIC_SUPABASE_ANON_KEY the server
 * client and proxy.ts use — see .env.local.example. The anon key is
 * meant to be public (it's already bundled into the compiled mobile app
 * the same way); every table it can touch is RLS-scoped server-side, not
 * secured by keeping this key secret.
 *
 * REQUIREMENT: Both env vars must be set. This client has no fallback URL
 * to prevent accidentally connecting to a live database during local
 * development or misconfigured deployments.
 */
export function createClient() {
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

	return createBrowserClient(url, anonKey);
}
