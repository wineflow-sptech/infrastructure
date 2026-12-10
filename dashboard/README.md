# Painel DevSecOps (Metatron)

Dashboard Grafana que mostra o caminho dos dados do WineFlow e o papel do Metatron nos testes de segurança. Roda localmente e não depende da AWS.

## Como rodar

Com o Docker aberto, nesta pasta:

```bash
docker compose up -d
```

Abra http://localhost:3000 (acesso anônimo, somente leitura). Para parar: `docker compose down`.

Para usar em outro Grafana, importe `dashboards/metatron-devsecops.json` e tenha um datasource TestData.

## O que o painel mostra

Monitorização unificada do WineFlow em uma tela. Todos os valores são simulados (TestData).

| Indicador | Estados |
|---|---|
| S3 · Data Lake | ATIVO / INATIVO |
| VPC · rede | SEGURA / ATENÇÃO / EXPOSTA |
| IA · Gemini / Grok | RODANDO / PARADA |
| ETL (PySpark) | ATIVA / INATIVA |
| Matriz de segurança | Achados abertos no Metatron: crítico, alto, médio e baixo |
| Saúde da plataforma | % de checagens OK |
| Leituras por sensor (colunas) | Leituras que chegaram ao S3 Bronze nas últimas 24h: vibração (1 por segundo), temperatura (a cada 10 s) e esteira (a cada 5 s) |
| Achados por ferramenta (colunas) | Quem encontrou cada achado: Nmap, Hydra, Metasploit, Trivy |
| Achados abertos x corrigidos (colunas) | 12 achados no total: 4 corrigidos e 8 abertos |

Os gráficos de achados batem com a matriz: os mesmos 8 achados abertos.

O VPC aparece como **ATENÇÃO** porque, no Terraform real, as portas 22 e 6901 aceitam qualquer IP.

### Saúde da plataforma

É a média de cinco checagens (1 = OK, 0 = falha): S3, VPC, IA, ETL e Metatron (Kali). O Grafana faz a conta. Com o VPC em atenção, 4 de 5 estão OK, então a saúde é **80%**. A cor fica verde a partir de 90%, laranja a partir de 70% e vermelha abaixo disso.

### Mudar um status

Em `dashboards/metatron-devsecops.json`, troque o texto do `csvContent` do painel (por exemplo, `status\nATIVO` → `status\nINATIVO`). Atualize também a linha correspondente no `csvContent` da Saúde (`VPC,0` → `VPC,1`) para a conta acompanhar. O Grafana recarrega o arquivo em alguns segundos.

## Roteiro de apresentação

1. KPIs do topo: a infraestrutura (S3, VPC) e a IA estão de pé?
2. Leituras por sensor: o pipeline de dados está recebendo os sensores.
3. Matriz de segurança e achados: o que os testes no Metatron encontraram, com qual ferramenta, e quanto já foi corrigido.
4. Rodapé: a saúde resume tudo em um número, e o ETL mostra se os dados estão sendo processados.

Os testes de segurança rodam somente no ambiente do Metatron, nunca no ambiente oficial do PI.
