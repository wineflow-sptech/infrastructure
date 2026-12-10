# Painel DevSecOps (Metatron)

Dashboard Grafana que mostra o caminho dos dados do WineFlow e o papel do Metatron nos testes de segurança. Roda localmente e não depende da AWS.

## Como rodar

Com o Docker aberto, nesta pasta:

```bash
docker compose up -d
```

Abra http://localhost:3000 (acesso anônimo, somente leitura). Para parar: `docker compose down`.

Para usar em outro Grafana, importe `dashboards/metatron-devsecops.json` e tenha um datasource TestData.

## O que é real e o que é ilustrativo

- **Existe hoje:** EC2 com os containers Kali e LocalStack, Nmap e buckets S3 bronze, silver e gold.
- **Planejado:** ingestão IoT, processamento, CI/CD, Hydra, Metasploit e integração com Gemini/Grok.
- **Ilustrativo:** leituras dos sensores (geradas pelo TestData), status dos cenários de ataque e parecer da IA. Nenhum ataque foi executado para gerar o painel.

## Roteiro de apresentação

O painel cabe em uma tela, no estilo de um centro de comando:

1. Faixa de status: o que está no ar (S3, Kali) e o que ainda é planejado (IA).
2. Matriz de segurança: achados por gravidade.
3. Sensores e ataques por ferramenta (Nmap, Hydra, Metasploit, Trivy, IA).
4. Metatron: o Kali ataca só a réplica no LocalStack, isolada do ambiente oficial.
5. Parecer da IA e rodapé com saúde da linha e score de segurança.

Use os testes somente contra o ambiente do Metatron.
