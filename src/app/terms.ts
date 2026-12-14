// Nomes dos textos que o cliente aceita antes dos números (D-078).

import type { ClientTerms } from './types.ts'

export const TERMS_TITLE: Record<ClientTerms['pending'][number]['key'], string> = {
  termos_uso: 'Termos de uso',
  politica_privacidade: 'Política de privacidade',
}
