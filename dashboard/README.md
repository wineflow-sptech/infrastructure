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

1. Faixa de status: o que está no ar e o que ainda é planejado.
2. Matriz de segurança: quantos achados, de que gravidade e em qual componente.
3. Sensores: vibração, temperatura e velocidade da esteira.
4. Caminho do dado: do sensor até a decisão do gestor.
5. Metatron: por que atacar um ambiente isolado, e não o oficial.
6. Pipeline DevSecOps: Nmap, Hydra e Metasploit entre o deploy e o laudo.
7. Camada de IA: como o Gemini/Grok prioriza os achados para a equipe revisar.

Use os testes somente contra o ambiente do Metatron.
