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
| Matriz de segurança | Achados validados nos testes do Metatron: crítico 1, alto 0, médio 1, baixo 1 |
| Saúde da plataforma | % de checagens OK |
| Achados por fase do teste (colunas por gravidade) | 1 · Nmap: SSH (22) exposto (médio). 2 · Metasploit: versão do OpenSSH no banner (baixo). 3 · Hydra: senha do KasmVNC (6901) descoberta (crítico) |
| Triagem IA + equipe (colunas) | A IA levantou 4 riscos; a equipe validou 3 e descartou 1 falso positivo (porta 5000 filtrada não é explorável) |

Os números vêm dos testes no Metatron (Nmap, Metasploit e Hydra) e batem com a matriz: 3 achados validados. A recomendação para o crítico é política de senha forte e verificação em duas etapas.

O VPC aparece como **ATENÇÃO** porque o Nmap encontrou o SSH (22) aberto para a internet. A API (5000) está filtrada pelo firewall.

### Saúde da plataforma

É a média de cinco checagens (1 = OK, 0 = falha): S3, VPC, IA, ETL e Metatron (Kali). O Grafana faz a conta. Com o VPC em atenção, 4 de 5 estão OK, então a saúde é **80%**. A cor fica verde a partir de 90%, laranja a partir de 70% e vermelha abaixo disso.

### Mudar um status

Em `dashboards/metatron-devsecops.json`, troque o texto do `csvContent` do painel (por exemplo, `status\nATIVO` → `status\nINATIVO`). Atualize também a linha correspondente no `csvContent` da Saúde (`VPC,0` → `VPC,1`) para a conta acompanhar. O Grafana recarrega o arquivo em alguns segundos.

## Roteiro de apresentação

1. KPIs do topo: a infraestrutura (S3, VPC) e a IA estão de pé?
2. Matriz de segurança e achados: o que cada fase do teste (Nmap → Metasploit → Hydra) encontrou e como a IA prioriza e a equipe valida.
3. Rodapé: a saúde resume tudo em um número, e o ETL mostra se os dados estão sendo processados.

Os testes de segurança rodam somente no ambiente do Metatron, nunca no ambiente oficial do PI.
