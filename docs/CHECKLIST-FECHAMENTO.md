# Roteiro do fechamento do mês (operação do piloto)

Um roteiro por mês, do dia em que as posições chegam até o último relatório apresentado. Os passos seguem o "Fluxo do mês" do SPEC. O console confere cada passo de novo e registra tudo na auditoria; este roteiro serve para ninguém esquecer nada. Copie a lista para cada mês.

Mês de referência: ____/______ · Quem conduz: __________________

## 1. Antes de importar (gestão)

- [ ] **Mercado:** a página Mercado mostra o CDI, o IPCA e o dólar sem atraso. O IPCA oficial do mês precisa estar lá antes da rodada.
- [ ] **Premissas:** a versão vigente é a que o comitê aprovou para este mês.
- [ ] **Famílias novas:** cadastro e primeira versão do plano feitos; plano revisado nos últimos 12 meses (se não, o console avisa).
- [ ] **Sugestões dos clientes do app:** a fila de cada responsável está respondida, para o plano do mês já ter as mudanças confirmadas.

## 2. Importar (gestão)

- [ ] Posições do mês (CSV, até 10 MB), com prévia e confirmação.
- [ ] PL oficial de cada família.
- [ ] Aportes e resgates do mês.
- [ ] O que entrou por engano: "Apagar posições" ou "Apagar movimentos" na família e importar de novo.

## 3. Conferir (gestão e comitê)

- [ ] "Conferir o mês": o PL bate com o extrato, com tolerância de 0,01%. PL que não bate volta para a importação.
- [ ] **Ativos sem classe:** o comitê mapeia na página Mapeamento. Ativo sem classe bloqueia a família.
- [ ] **Rentabilidade fora da faixa:** quem importou confere as posições, os movimentos e o PL e confirma, ou corrige e importa de novo.
- [ ] Família reprovada fica fora do fechamento, com o motivo anotado, e não segura as outras.

## 4. Rodar e fechar (gestão)

- [ ] "Rodar o mês" com as famílias conferidas; todas terminam sem erro.
- [ ] **Chance de cada família:** olhar as que estão abaixo de 70%, as que caíram mais de 5 p.p. e as de 99% ou mais. Número estranho volta para a conferência.
- [ ] Fechar o mês CADM e o mês AI. Depois do fechamento, as famílias não mudam mais.

## 5. Relatórios CADM (gestão)

Para cada família CADM:
- [ ] Rascunho com os números congelados.
- [ ] Revisão: o comentário da gestão (o único texto livre, sem recomendar produto, ativo ou alocação) e até três cenários "E se?".
- [ ] **Aprovação por outra pessoa da gestão (quatro olhos).** Quem preparou não aprova.
- [ ] Apresentação na reunião (modo apresentação) ou PDF enviado pela gestão, com a data e a forma registradas.

## 6. Clientes do app (gestão e responsáveis)

- [ ] "Avisar clientes" na página Mês: o e-mail sem valores avisa que os números saíram. Quem falhou pode ser avisado de novo; quem recebeu não recebe outra vez.
- [ ] Novos clientes: o responsável cria o login no console e passa a senha provisória por um canal seguro, nunca pelo mesmo e-mail.
- [ ] Clientes que saíram: "Tirar acesso" no console.

## 7. Depois do fechamento

- [ ] **Auditoria:** a compliance olha por amostragem os acessos e as aprovações do mês.
- [ ] **Desbloqueios:** o comitê desbloqueou só quem pediu e conferiu a identidade antes.
- [ ] **Backups:** o backup diário está em dia. No último mês de cada trimestre, fazer o teste de restauração e registrar o resultado.
- [ ] **Piloto:** anotar os erros de conferência e o retorno da gestão e dos clientes. O portão da Fase 4 pede dois fechamentos sem erro de conferência.
