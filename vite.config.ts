import tailwindcss from '@tailwindcss/vite'
import react from '@vitejs/plugin-react'
import { fileURLToPath } from 'node:url'
import { defineConfig, loadEnv, type Connect, type Plugin } from 'vite'
import { headersFile, REDIRECTS, securityHeaders, supabaseOrigin } from './src/deploy/securityHeaders.ts'

const page = (name: string) => fileURLToPath(new URL(name, import.meta.url))

/**
 * Duas páginas: o console (index.html) e o app dos clientes AI (app.html, em /app). O app não leva o código das telas
 * do console (D-071). No servidor local e na prévia, os caminhos de /app servem app.html.
 */
function appPage(): Plugin {
  const rewrite: Connect.NextHandleFunction = (req, _res, next) => {
    if (req.url && /^\/app(\/|\?|$)/.test(req.url)) req.url = '/app.html'
    next()
  }
  return {
    name: 'aware-app-page',
    configureServer: (server) => void server.middlewares.use(rewrite),
    configurePreviewServer: (server) => void server.middlewares.use(rewrite),
  }
}

/**
 * Publicação (D-080): o build grava `_headers` e `_redirects` com a política de conteúdo do projeto do Supabase; a
 * prévia aplica os mesmos cabeçalhos. O servidor de desenvolvimento fica sem eles (a recarga automática do Vite).
 */
function publishing(supabase: string | null): Plugin {
  return {
    name: 'aware-publishing',
    configurePreviewServer: (server) =>
      void server.middlewares.use((_req, res, next) => {
        for (const [k, v] of Object.entries(securityHeaders(supabase))) res.setHeader(k, v)
        next()
      }),
    generateBundle() {
      if (!supabase) this.warn('VITE_SUPABASE_URL vazio: a política de conteúdo sai sem o endereço do Supabase.')
      this.emitFile({ type: 'asset', fileName: '_headers', source: headersFile(supabase) })
      this.emitFile({ type: 'asset', fileName: '_redirects', source: REDIRECTS })
    },
  }
}

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), 'VITE_')
  const supabase = supabaseOrigin(process.env.VITE_SUPABASE_URL ?? env.VITE_SUPABASE_URL)
  return {
    plugins: [react(), tailwindcss(), appPage(), publishing(supabase)],
    build: { rollupOptions: { input: { console: page('index.html'), app: page('app.html') } } },
  }
})
