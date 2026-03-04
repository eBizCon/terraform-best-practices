# Quickstart – App Service in einer Datei

Minimaler Startpunkt: **Alles in einer einzigen `main.tf`** – Provider, Variablen, Ressourcen, Outputs.

## So geht's los

```bash
cd samples/quickstart

# tfvars anlegen
cp terraform.tfvars.example terraform.tfvars
# → subscription_id eintragen

terraform init
terraform plan
terraform apply
```

Nach dem Apply die App-URL aus dem Output im Browser öffnen.

## Aufräumen

```bash
terraform destroy
```

## Wie geht es weiter?

Dieses Quickstart zeigt den **einfachsten Weg**. Für ein produktionsnahes Setup schaut euch das Zielszenario an:

→ **[`samples/appservice/`](../appservice/)** – Die gleiche App, aber sauber strukturiert:

| Quickstart (hier)             | Zielbild (`samples/appservice/`)          |
|-------------------------------|-------------------------------------------|
| Alles in einer Datei          | Aufgeteilt in versions, providers, variables, locals, main, outputs |
| Ressourcen direkt angelegt    | Wiederverwendbares Modul aus `modules/appservice/` |
| Feste Werte                   | Variablen mit Validierung, Locals mit Naming Convention |
| Keine Extras                  | Monitoring, Autoscaling, IP-Restrictions optional zuschaltbar |
| Ein Environment               | Workspaces für dev/staging/prod |
