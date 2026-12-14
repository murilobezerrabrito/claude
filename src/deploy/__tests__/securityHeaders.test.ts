import { describe, expect, it } from 'vitest'
import { contentSecurityPolicy, headersFile, REDIRECTS, securityHeaders, supabaseOrigin } from '../securityHeaders.ts'

const directives = (csp: string) => new Map(csp.split('; ').map((d) => [d.split(' ')[0], d.split(' ').slice(1)]))

describe('cabeçalhos de segurança da publicação (D-080)', () => {
  it('a origem do Supabase sai sem caminho, e endereço que não é http(s) é recusado', () => {
    expect(supabaseOrigin('https://abcdefgh.supabase.co/')).toBe('https://abcdefgh.supabase.co')
    expect(supabaseOrigin('http://127.0.0.1:54321')).toBe('http://127.0.0.1:54321')
    expect(supabaseOrigin(undefined)).toBeNull()
    expect(() => supabaseOrigin('javascript:alert(1)')).toThrow()
  })

  it('a política só fala com o próprio site e o projeto do Supabase, sem eval e sem quadros de fora', () => {
    const d = directives(contentSecurityPolicy('https://abcdefgh.supabase.co'))
    expect(d.get('default-src')).toEqual(["'self'"])
    expect(d.get('connect-src')).toEqual(["'self'", 'https://abcdefgh.supabase.co'])
    expect(d.get('script-src')).toEqual(["'self'", "'wasm-unsafe-eval'"])
    expect(d.get('frame-ancestors')).toEqual(["'none'"])
    expect(d.get('object-src')).toEqual(["'none'"])
    expect(d.has('upgrade-insecure-requests')).toBe(true)
    const all = [...d.values()].flat()
    expect(all).not.toContain("'unsafe-eval'")
    expect(all.some((s) => s === '*' || s === 'https:' || s.includes('*'))).toBe(false)
  })

  it('no ambiente local (http), a política não força https', () => {
    expect(directives(contentSecurityPolicy('http://127.0.0.1:54321')).has('upgrade-insecure-requests')).toBe(false)
    expect(directives(contentSecurityPolicy(null)).get('connect-src')).toEqual(["'self'"])
  })

  it('o arquivo _headers leva todos os cabeçalhos em todas as páginas e guarda os arquivos com hash', () => {
    const file = headersFile('https://abcdefgh.supabase.co')
    for (const [k, v] of Object.entries(securityHeaders('https://abcdefgh.supabase.co'))) expect(file).toContain(`  ${k}: ${v}\n`)
    expect(file.startsWith('/*\n')).toBe(true)
    expect(file).toContain('/assets/*\n  Cache-Control: public, max-age=31536000, immutable')
    expect(securityHeaders(null)['Strict-Transport-Security']).toMatch(/^max-age=\d{8}; includeSubDomains$/)
  })

  it('o app fica em /app e o resto é o console, como no servidor local', () => {
    expect(REDIRECTS.split('\n').filter(Boolean)).toEqual(['/app /app.html 200', '/app/* /app.html 200', '/* /index.html 200'])
  })
})
