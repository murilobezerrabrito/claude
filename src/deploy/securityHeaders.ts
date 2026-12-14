// Cabeçalhos de segurança e regras de rota da publicação (Fase 4a; SPEC, "Segurança"; D-080). O build grava
// `dist/_headers` e `dist/_redirects` (o formato da Netlify e do Cloudflare Pages) e a prévia local (`vite preview`)
// aplica os mesmos cabeçalhos, para os testes no navegador rodarem com a política valendo.
// Política de conteúdo: só o próprio site e o projeto do Supabase; o WebAssembly do PDF do relatório
// (`wasm-unsafe-eval`, sem `unsafe-eval`); o "E se?" num worker do próprio site; a prévia do PDF em `blob:`; o QR do
// autenticador em `data:`; nenhuma página de fora pode pôr o console ou o app num quadro.

/** A origem do projeto do Supabase (`https://xyz.supabase.co`), ou nada se o endereço não veio. */
export function supabaseOrigin(url: string | undefined): string | null {
  if (!url) return null
  const u = new URL(url)
  if (u.protocol !== 'https:' && u.protocol !== 'http:') throw new Error(`Endereço do Supabase inválido: ${url}`)
  return u.origin
}

export function contentSecurityPolicy(supabase: string | null): string {
  const remote = supabase?.startsWith('https:') ?? false
  const directives: [string, ...string[]][] = [
    ['default-src', "'self'"],
    ['script-src', "'self'", "'wasm-unsafe-eval'"],
    ['style-src', "'self'", "'unsafe-inline'"],
    ['img-src', "'self'", 'data:', 'blob:'],
    ['font-src', "'self'", 'data:'],
    ['connect-src', "'self'", ...(supabase ? [supabase] : [])],
    ['worker-src', "'self'", 'blob:'],
    ['frame-src', 'blob:'],
    ['object-src', "'none'"],
    ['base-uri', "'self'"],
    ['form-action', "'self'"],
    ['frame-ancestors', "'none'"],
    // Só na nuvem: no ambiente local, o Supabase responde em http.
    ...(remote ? [['upgrade-insecure-requests'] as [string]] : []),
  ]
  return directives.map((d) => d.join(' ')).join('; ')
}

export function securityHeaders(supabase: string | null): Record<string, string> {
  return {
    'Content-Security-Policy': contentSecurityPolicy(supabase),
    'Strict-Transport-Security': 'max-age=63072000; includeSubDomains',
    'X-Content-Type-Options': 'nosniff',
    'X-Frame-Options': 'DENY',
    'Referrer-Policy': 'no-referrer',
    'Cross-Origin-Opener-Policy': 'same-origin',
    'Permissions-Policy': 'camera=(), microphone=(), geolocation=(), payment=(), usb=(), interest-cohort=()',
  }
}

/** `dist/_headers`: os cabeçalhos em todas as páginas; os arquivos com hash no nome guardados por um ano. */
export function headersFile(supabase: string | null): string {
  const lines = ['/*', ...Object.entries(securityHeaders(supabase)).map(([k, v]) => `  ${k}: ${v}`)]
  lines.push('', '/assets/*', '  Cache-Control: public, max-age=31536000, immutable', '')
  return lines.join('\n')
}

/** `dist/_redirects`: /app e o que vem depois servem o app; o resto serve o console. */
export const REDIRECTS = ['/app /app.html 200', '/app/* /app.html 200', '/* /index.html 200', ''].join('\n')
