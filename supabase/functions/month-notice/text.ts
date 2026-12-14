// O texto do aviso mensal: o corpo é o texto legal `email_mensal` aprovado pela compliance, com [mês] e [link]
// preenchidos; o assunto é fixo e também não traz valores (D-079).

const MONTHS = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro',
  'dezembro']

/** "2026-11-30" → "novembro de 2026". */
export function monthLabel(ref: string): string {
  const [year, month] = ref.split('-').map(Number)
  return `${MONTHS[month - 1]} de ${year}`
}

export function noticeEmail(body: string, month: string, link: string): { subject: string; text: string } {
  return {
    subject: `AWARE Investments: os números de ${month} já estão no app`,
    text: body.replaceAll('[mês]', month).replaceAll('[link]', link),
  }
}
