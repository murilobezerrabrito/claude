# Proposta ao comitê: cenários de crise com dados históricos

Preparada em 14/12/2026 para o comitê calibrar a tabela "Choques e testes de estresse" do SPEC, que diz: "Os valores abaixo são ilustrativos; o comitê calibra com as séries históricas". **Nada aqui muda as premissas, a tabela de choques nem o motor.** São números para o comitê decidir; a mudança, se houver, entra no SPEC com a aprovação de Murilo e numa nova versão de premissas (D-077).

## Fontes

| Dado | Fonte | Data |
|---|---|---|
| Quedas da bolsa americana desde 2007: pico, fundo e queda em dólar do mercado americano (LICS All, todas as ações americanas pesadas pelo valor de mercado) e do EWZ (fundo de ações brasileiras negociado em dólar) | Liqn, `get_big_market_days` | 11/12/2026 |
| Retorno mensal do SPY (S&P 500), em dólar, de nov/2016 a nov/2026 | Liqn, `get_factor_monthly_returns` | 14/12/2026 |
| Dólar de venda (PTAX), diário | Banco Central, SGS série 1 | 14/12/2026 |
| IPCA mensal | Banco Central, SGS série 433 | até nov/2026 |

Conta: retorno em reais acima do IPCA = (1 + retorno em dólar) × (dólar no fim ÷ dólar no início) ÷ (1 + IPCA do período) − 1. O dólar é o do dia ou do último dia útil antes dele. Nos episódios, o IPCA é o dos meses seguintes ao mês do pico até o mês do fundo. Os dados brutos do Liqn não entram no repositório, porque os termos de uso ainda não foram conferidos; ficam só os números derivados.

## 1. As quedas americanas, vistas em reais

| Episódio | Período (pico → fundo) | Ações americanas, em dólar | Dólar | IPCA | **Ações americanas, em reais acima do IPCA** | Ações brasileiras (EWZ), em reais acima do IPCA |
|---|---|---|---|---|---|---|
| Crise de 2008 | jul/2007 → mar/2009 | −57,3% | +27,3% | 9,4% | **−50,3%** | −39,8% |
| Dívida europeia | abr → jul/2010 | −15,6% | +0,9% | 0,4% | **−15,2%** | −12,5% |
| Rebaixamento dos EUA | abr → out/2011 | −19,8% | +19,6% | 2,1% | **−6,1%** | −22,2% |
| Queda de 2015 | jun/2015 → fev/2016 | −15,9% | +27,7% | 6,5% | **+0,9%** | −31,6% |
| 4º trimestre de 2018 | set → dez/2018 | −20,2% | −5,2% | 0,4% | **−24,7%** | +6,5% |
| COVID | fev → mar/2020 | −35,0% | +16,2% | 0,1% | **−24,6%** | −44,9% |
| Baixa de 2022 | nov/2021 → out/2022 | −26,2% | −5,0% | 5,5% | **−33,6%** | +3,7% |
| Tarifas de 2025 | fev → abr/2025 | −19,0% | +4,2% | 1,0% | **−16,5%** | −8,4% |
| Queda de out/2026 (sem recuperação até 11/12) | out → nov/2026 | −12,5% | +18,5% | 0,4% | **+3,3%** | −21,6% |

## 2. O SPY ano a ano, em reais acima do IPCA

| Ano | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 |
|---|---|---|---|---|---|---|---|---|---|
| Em dólar | +21,7% | −4,6% | +31,2% | +18,3% | +28,7% | −18,2% | +26,2% | +24,9% | +17,7% |
| Em reais acima do IPCA | +20,0% | +7,7% | +30,9% | +46,0% | +25,6% | **−27,7%** | +11,9% | +52,4% | +0,3% |

- Piores 12 meses da série mensal (nov/2016 a nov/2026): −27,7%, de jan a dez/2022.
- Volatilidade anual dos retornos mensais em reais acima do IPCA: 17,0%. A premissa da classe Internacional é 16,0%.
- A média do período, cerca de 16% ao ano, vem de uma década muito acima do normal para a bolsa americana. Não serve para rever o retorno esperado de 5,5%.

## 3. O que os números sugerem

1. **O dólar não protegeu sempre.** Em 6 dos 9 episódios, as ações americanas caíram mais de 15% em reais acima do IPCA. A alta do dólar compensou toda ou quase toda a queda em 2011, 2015 e out/2026. Em 2008, mesmo com o dólar 27% mais caro, a queda em reais foi de 50%.
2. **"Crise como a de 2008" dá à classe Internacional +5 p.p.** O retorno do 1º ano do cenário fica em cerca de +10,5% acima do IPCA (5,5% esperado + 5 p.p.). No episódio de 2008, as ações americanas caíram 50,3% em reais acima do IPCA, ao longo de 20 meses. Duas leituras para o comitê comparar:
   - Os piores 12 meses com série mensal (2022, −27,7%) dariam um choque de cerca de −33 p.p.
   - O episódio de 2008 inteiro dentro de um ano daria um choque de cerca de −56 p.p.
   A D-007 já registrou que o choque genérico do "E se?" faz a classe Internacional cair, por ser mais conservador que o cenário pronto de 2008.
3. **Ações Brasil (−35 p.p. no cenário de 2008) parece coerente.** O 1º ano do cenário fica em cerca de −28,5%. Pelo EWZ convertido para reais, as ações brasileiras caíram 39,8% acima do IPCA ao longo dos 20 meses de 2008, e 44,9% em um mês na COVID. O EWZ é só uma aproximação do Ibovespa, que o Liqn não cobre; para a calibração final, o comitê usa o próprio Ibovespa.
4. **Correlações da classe Internacional com as classes locais (hoje de −0,05 a −0,25).** Nos episódios, a classe Internacional caiu menos que a bolsa brasileira em 2011, 2015, COVID e out/2026. Caiu mais em 2008, 2010, 2018, 2022 e 2025, quando a bolsa brasileira subiu ou caiu menos. Com nove episódios não dá para estimar correlação; vale o comitê conferir com as séries completas.

## 4. Limites

- Ações americanas não são "ações globais": o S&P 500 e o mercado americano são uma parte da classe Internacional.
- Não foi conferido se o retorno mensal do SPY no Liqn inclui dividendos. Se não incluir, os anos ficam cerca de 1,5 p.p. por ano abaixo do retorno total.
- A série mensal do Liqn começa em nov/2016; para 2008, só há o episódio de pico a fundo, sem o ano-calendário.
- Os episódios têm durações diferentes, de um mês (COVID) a 20 meses (2008); o choque do SPEC soma pontos percentuais por ano.
- Inflação alta e década perdida, os outros dois cenários prontos, não foram tratados aqui: o Liqn não cobre juros nem títulos brasileiros.

## 5. Para o comitê decidir

1. O choque da classe Internacional no cenário "Crise como a de 2008" continua em +5 p.p. ou passa a ser negativo, e em quanto?
2. Vale acrescentar cenários prontos com datas reais (ex.: "Uma queda como a da COVID")? Para isso, o comitê calibra todas as classes, inclusive as locais com as séries brasileiras, e a lista de cenários prontos do "E se?" muda no SPEC.
3. As correlações da classe Internacional são conferidas com as séries completas?
4. O Liqn entra como fonte de dados do comitê? Para o console ou o servidor usarem o Liqn, é preciso contratar a API, conferir se os termos permitem mostrar os dados a clientes e incluí-lo na tabela "Dados de mercado" do SPEC (D-077).
