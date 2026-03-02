# 📋 Terraform CLI Cheatsheet

Kurzreferenz der wichtigsten Terraform-Befehle für den Workshop.

> **Hinweis:** Alle Befehle im jeweiligen Sample-Verzeichnis ausführen (z.B. `cd samples/appservice`).

---

## Grundlegende Befehle

| Befehl               | Beschreibung                                         |
| -------------------- | ---------------------------------------------------- |
| `terraform init`     | Projekt initialisieren, Provider herunterladen       |
| `terraform validate` | Syntax und Konfiguration prüfen (kein Azure-Zugriff) |
| `terraform plan`     | Dry-Run: zeigt geplante Änderungen                   |
| `terraform apply`    | Änderungen tatsächlich durchführen                   |
| `terraform destroy`  | Alle verwalteten Ressourcen löschen                  |

---

## Formatierung & Validierung

| Befehl                     | Beschreibung                              |
| -------------------------- | ----------------------------------------- |
| `terraform fmt`            | Code automatisch formatieren              |
| `terraform fmt -check`     | Prüfen ob Code formatiert ist (für CI/CD) |
| `terraform fmt -recursive` | Auch Unterordner formatieren              |
| `terraform validate`       | Konfiguration auf Fehler prüfen           |

---

## Plan & Apply Optionen

```bash
terraform plan -out=plan.tfplan           # Plan in Datei speichern
terraform apply plan.tfplan               # Gespeicherten Plan anwenden

terraform plan -var="environment=staging" # Variable überschreiben
terraform plan -var-file="prod.tfvars"    # Andere tfvars-Datei verwenden

terraform apply -auto-approve             # Ohne Bestätigung anwenden (Vorsicht!)
terraform apply -target=azurerm_resource_group.main  # Nur eine Ressource anwenden

terraform destroy -target=azurerm_public_ip.vm       # Nur eine Ressource löschen
```

---

## State-Befehle

```bash
terraform state list                                  # Alle verwalteten Ressourcen
terraform state show azurerm_resource_group.main      # Details einer Ressource
terraform state mv azurerm_vm.old azurerm_vm.new      # Ressource umbenennen
terraform state rm azurerm_resource_group.main        # Ressource aus State entfernen

terraform state pull                                  # Remote State herunterladen
terraform state push                                  # Lokalen State hochladen
```

---

## Output-Befehle

```bash
terraform output                          # Alle Outputs anzeigen
terraform output app_url                  # Einzelnen Output abfragen
terraform output -json                    # Alle Outputs als JSON
terraform output -raw app_url             # Ohne Anführungszeichen (für Skripting)
```

---

## Workspaces (Environments)

```bash
terraform workspace list                  # Alle Workspaces anzeigen (* = aktiv)
terraform workspace show                  # Aktuellen Workspace anzeigen
terraform workspace new staging           # Neuen Workspace erstellen & wechseln
terraform workspace select default        # Zum Default-Workspace wechseln
terraform workspace select prod           # Zu einem benannten Workspace wechseln
terraform workspace delete staging        # Workspace löschen (State muss leer sein!)
```

> **Tipp:** In unserem Projekt steuert der Workspace-Name das Environment und damit alle Ressourcennamen.
> `terraform workspace new prod` → alle Ressourcen bekommen `-prod` statt `-dev`.

---

## Import

```bash
terraform import azurerm_resource_group.main /subscriptions/.../resourceGroups/rg-name
                                          # Bestehende Ressource importieren
```

---

## Debugging & Logging

```bash
TF_LOG=DEBUG terraform plan               # Detailliertes Logging aktivieren
TF_LOG=INFO terraform apply               # Info-Level Logging

terraform console                         # Interaktive Konsole starten
# → Expressions testen: var.location, local.name_prefix, etc.

terraform graph | dot -Tpng > graph.png   # Dependency-Graph visualisieren
```

---

## Nützliche Azure CLI Befehle

```bash
az login                                  # Bei Azure anmelden
az account list -o table                  # Subscriptions anzeigen
az account set --subscription "ID"        # Subscription wechseln
az account show --query id -o tsv         # Aktuelle Subscription ID

az group list -o table                    # Resource Groups anzeigen
az webapp list -o table                   # App Services anzeigen
az vm list -o table                       # VMs anzeigen
```

---

## Häufige Fehlermeldungen

| Fehler                                               | Ursache                                   | Lösung                                    |
| ---------------------------------------------------- | ----------------------------------------- | ----------------------------------------- |
| `Error: No configuration files`                      | Falsches Verzeichnis                      | `cd samples/appservice` (oder vm/storage) |
| `Error: Failed to query available provider packages` | Kein Internet / Registry nicht erreichbar | Internetverbindung prüfen                 |
| `Error: building AzureRM Client`                     | Nicht eingeloggt                          | `az login` ausführen                      |
| `Error: A resource with the ID already exists`       | Ressource existiert schon                 | `terraform import` oder manuell löschen   |
| `Error: Invalid value for variable`                  | Validation-Regel verletzt                 | Wert in `terraform.tfvars` korrigieren    |
| `Error: Resource already managed by Terraform`       | Doppelter Import                          | `terraform state list` prüfen             |
