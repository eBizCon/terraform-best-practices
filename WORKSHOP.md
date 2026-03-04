# 🎓 Terraform Azure Workshop – Schritt-für-Schritt Anleitung

Dieser Workshop führt dich durch die Grundlagen von Terraform anhand eines realen Azure-Beispiels. Jede Station erklärt ein Kernkonzept – am Ende hast du eine vollständige, **modular aufgebaute** Infrastruktur in Azure deployt.

> **Projektstruktur:** Die Module liegen in `modules/`, die Samples in `samples/`. Für den Einstieg gibt es `samples/quickstart/` (alles in einer Datei), als Zielbild dient `samples/appservice/` (sauber strukturiert + Module).

> **Dauer:** ca. 2–3 Stunden  
> **Voraussetzungen:** Azure CLI installiert, Azure Subscription vorhanden, Grundkenntnisse in der Kommandozeile

---

## Übersicht der Stationen

```
Station 1:  Was ist Terraform?          → Grundverständnis
Station 2:  versions.tf                 → Versionierung & Reproduzierbarkeit
Station 3:  providers.tf                → Verbindung zu Azure herstellen
Station 4:  variables.tf                → Konfiguration flexibel machen
Station 5:  terraform.tfvars            → Werte zuweisen
Station 6:  locals.tf                   → Berechnete Werte & Naming
Station 7:  data.tf                     → Bestehende Daten auslesen
Station 8:  Module verstehen            → Wiederverwendbare Bausteine
Station 9:  modules/networking          → Netzwerk-Modul im Detail
Station 10: modules/compute             → Compute-Modul im Detail
Station 11: main.tf                    → Module aufrufen & verketten
Station 12: outputs.tf                  → Ergebnisse ausgeben
Station 13: Workspaces                  → Mehrere Umgebungen mit einem Codebase
Station 14: Der Terraform Workflow      → init, plan, apply, destroy
Station 15: State & Backend             → State verstehen
Station 16: Aufräumen                   → Infrastruktur abbauen
```

---

## Station 1: Was ist Terraform?

### Das Problem

Stell dir vor, du musst 50 VMs in Azure erstellen. Per Portal klickst du dich durch Wizard nach Wizard. Dann kommt die Anforderung: "Bitte alles nochmal in einer zweiten Region."

### Die Lösung: Infrastructure as Code (IaC)

Terraform ist ein Werkzeug, mit dem du Infrastruktur **als Code** beschreibst. Statt im Portal zu klicken, schreibst du Text-Dateien, die beschreiben, **was** du haben möchtest. Terraform kümmert sich um das **wie**.

### Kernprinzipien

| Prinzip                   | Erklärung                                                    |
| ------------------------- | ------------------------------------------------------------ |
| **Deklarativ**            | Du beschreibst den Zielzustand, nicht die einzelnen Schritte |
| **Idempotent**            | Mehrfaches Ausführen erzeugt immer das gleiche Ergebnis      |
| **Versionierbar**         | Code in Git = Änderungshistorie, Reviews, Rollbacks          |
| **Plattformübergreifend** | Ein Werkzeug für Azure, AWS, GCP und hunderte weitere        |

### Vergleich: Portal vs. Terraform

```
Portal (Imperativ):                    Terraform (Deklarativ):
─────────────────────                  ─────────────────────
1. Gehe zu Resource Groups             resource "azurerm_resource_group" "main" {
2. Klicke "Erstellen"                    name     = "rg-workshop-dev"
3. Gib Namen ein                         location = "westeurope"
4. Wähle Region                        }
5. Klicke "Überprüfen + Erstellen"
6. Klicke "Erstellen"
```

**Vorteil Terraform:** Der Code ist deine Dokumentation. Jeder kann lesen, was existiert.

---

## Station 2: `versions.tf` – Versionierung

📄 **Öffne:** [`samples/appservice/versions.tf`](samples/appservice/versions.tf)

### Was passiert hier?

```hcl
terraform {
  required_version = ">= 1.9.0"        # Mindestversion von Terraform selbst

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"     # Wo der Provider herkommt
      version = "~> 4.14"               # Welche Version erlaubt ist
    }
  }
}
```

### Warum ist das wichtig?

- **Reproduzierbarkeit:** Jeder im Team nutzt kompatible Versionen
- **Stabilität:** Verhindert versehentliche Breaking Changes durch Provider-Updates

### Version Constraints verstehen

| Operator | Beispiel          | Bedeutung                             |
| -------- | ----------------- | ------------------------------------- |
| `=`      | `= 4.14.0`        | Genau diese Version                   |
| `>=`     | `>= 1.9.0`        | Diese oder jede neuere Version        |
| `~>`     | `~> 4.14`         | `>= 4.14.0` und `< 5.0.0` (empfohlen) |
| `>=, <`  | `>= 4.14, < 4.20` | Bereich eingrenzen                    |

### 💡 Aufgabe

> Schau dir die Datei an und überlege: Was passiert, wenn jemand Terraform Version 1.8 benutzt?  
> **Antwort:** Terraform bricht mit einer Fehlermeldung ab und verweigert die Ausführung.

---

## Station 3: `providers.tf` – Verbindung zu Azure

📄 **Öffne:** [`samples/appservice/providers.tf`](samples/appservice/providers.tf)

### Was passiert hier?

Der Provider ist das **Plugin**, das Terraform mit Azure verbindet. Ohne Provider weiß Terraform nichts über Azure-Ressourcen.

```hcl
provider "azurerm" {
  subscription_id = var.subscription_id     # In welcher Subscription arbeiten wir?

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true   # Sicherheitsnetz
    }
  }
}
```

### Wichtige Punkte

- **Authentifizierung:** Terraform nutzt die Azure CLI Session (`az login`)
- **Features-Block:** Konfiguriert das Verhalten des Providers
- **`prevent_deletion_if_contains_resources`:** Verhindert versehentliches Löschen einer Resource Group, die noch Ressourcen enthält

### 💡 Aufgabe

> Was passiert, wenn du `az login` nicht ausgeführt hast und `terraform plan` startest?  
> **Antwort:** Terraform kann sich nicht bei Azure authentifizieren und zeigt einen Fehler.

---

## Station 4: `variables.tf` – Eingabeparameter

📄 **Öffne:** [`samples/appservice/variables.tf`](samples/appservice/variables.tf)

### Was sind Variables?

Variables machen deine Konfiguration **wiederverwendbar**. Statt Werte fest im Code zu schreiben, definierst du Parameter, die von außen gesetzt werden können.

### Anatomie einer Variable

```hcl
variable "environment" {
  description = "Umgebungsname"          # Was macht diese Variable?
  type        = string                   # Welcher Datentyp?
  default     = "dev"                    # Optionaler Standardwert

  validation {                           # Eigene Prüfregeln
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Muss 'dev', 'staging' oder 'prod' sein."
  }
}
```

### Datentypen

| Typ            | Beispiel              | Verwendung             |
| -------------- | --------------------- | ---------------------- |
| `string`       | `"westeurope"`        | Einzelne Textwerte     |
| `number`       | `42`                  | Zahlen                 |
| `bool`         | `true` / `false`      | Ja/Nein-Entscheidungen |
| `list(string)` | `["10.0.0.0/16"]`     | Geordnete Listen       |
| `map(string)`  | `{ "key" = "value" }` | Schlüssel-Wert-Paare   |

### Besondere Attribute

- **`sensitive = true`:** Wert wird in der Konsolenausgabe maskiert (z.B. SSH-Keys)
- **`validation`:** Eigene Regeln, die fehlerhafte Eingaben abfangen

### Rangfolge der Variablen-Werte (Priorität aufsteigend)

1. `default` in der Variable-Definition
2. `terraform.tfvars` Datei
3. `*.auto.tfvars` Dateien
4. `-var-file=datei.tfvars` beim Aufruf
5. `-var="name=wert"` beim Aufruf
6. Umgebungsvariable `TF_VAR_name`

### 💡 Aufgabe

> Setze `environment` auf `"test"` in `terraform.tfvars` und führe `terraform validate` aus.  
> Was passiert? Die Validation-Regel greift und zeigt den Fehler.

---

## Station 5: `terraform.tfvars` – Werte zuweisen

📄 **Öffne:** [`samples/appservice/terraform.tfvars.example`](samples/appservice/terraform.tfvars.example)

### Was passiert hier?

Diese Datei setzt die **konkreten Werte** für die in `variables.tf` definierten Parameter.

```hcl
subscription_id = "00000000-0000-0000-0000-000000000000"
location        = "westeurope"
environment     = "dev"

common_tags = {
  "Projekt"   = "Azure Migration Workshop"
  "ManagedBy" = "Terraform"
}
```

### Best Practices

- **`terraform.tfvars`** wird automatisch geladen → nie ins Git einchecken (enthält ggf. Secrets)
- **`terraform.tfvars.example`** als Vorlage ins Git einchecken (ohne echte Werte)
- **Pro Umgebung eine Datei:** `dev.tfvars`, `staging.tfvars`, `prod.tfvars`

### 💡 Aufgabe

```bash
cd samples/appservice

# Erstelle deine eigene tfvars-Datei
cp terraform.tfvars.example terraform.tfvars

# Trage deine Subscription ID ein
az account show --query id -o tsv
# → Kopiere die ID in terraform.tfvars
```

---

## Station 6: `locals.tf` – Berechnete Werte

📄 **Öffne:** [`samples/appservice/locals.tf`](samples/appservice/locals.tf)

### Was sind Locals?

Locals sind **berechnete Zwischenwerte**. Sie vermeiden Wiederholungen und halten den Code sauber.

### Beispiel: Naming Convention

```hcl
locals {
  name_prefix = "${var.project_name}-${local.environment}"
  # Ergebnis: "workshop-dev"
}
```

Dieses Prefix wird dann überall verwendet:

- Resource Group → `rg-workshop-dev`
- App Service Plan → `plan-workshop-dev`
- App Service → `app-workshop-dev`

### Beispiel: Tag Merging

```hcl
locals {
  default_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  tags = merge(local.default_tags, var.common_tags)
}
```

`merge()` kombiniert zwei Maps. Benutzerdefinierte Tags überschreiben Standard-Tags bei Namenskonflikten.

### Variable vs. Local – Wann was?

|                   | Variable          | Local                 |
| ----------------- | ----------------- | --------------------- |
| **Zweck**         | Eingabe von außen | Interne Berechnung    |
| **Gesetzt durch** | Benutzer / tfvars | Automatisch berechnet |
| **Beispiel**      | `var.environment` | `local.name_prefix`   |

### 💡 Aufgabe

> Ändere `project_name` auf `"myapp"` und `environment` auf `"staging"`. Wie ändern sich die Ressourcennamen?  
> **Antwort:** Alle Ressourcen bekommen das Prefix `myapp-staging` (z.B. `rg-myapp-staging`).

---

## Station 7: `data.tf` – Bestehende Daten auslesen

📄 **Öffne:** `data.tf` (z.B. im VM-Sample: [`samples/vm/`](samples/vm/))

### Was sind Data Sources?

Data Sources **lesen** Informationen aus Azure, ohne etwas zu **verändern**. Sie sind das Gegenstück zu Resources.

```hcl
data "azurerm_client_config" "current" {}
# → Gibt Informationen über den angemeldeten Benutzer zurück

data "azurerm_subscription" "current" {}
# → Gibt Informationen über die aktuelle Subscription zurück
```

### Resource vs. Data Source

|               | Resource                             | Data Source                      |
| ------------- | ------------------------------------ | -------------------------------- |
| **Keyword**   | `resource`                           | `data`                           |
| **Aktion**    | Erstellt/Ändert/Löscht               | Nur Lesen                        |
| **Beispiel**  | `resource "azurerm_virtual_network"` | `data "azurerm_virtual_network"` |
| **Im State?** | Ja, wird verwaltet                   | Ja, aber nur als Referenz        |

### Typische Anwendungsfälle

- Bestehende Resource Group referenzieren, die nicht von Terraform verwaltet wird
- Aktuelle Subscription-Details abfragen
- Verfügbare VM-Größen in einer Region auflisten

---

## Station 8: Module verstehen – Wiederverwendbare Bausteine

### Was ist ein Modul?

Ein Modul ist ein **eigenständiger Ordner** mit Terraform-Dateien (`main.tf`, `variables.tf`, `outputs.tf`), der eine bestimmte Aufgabe kapselt. Denke an Module wie an **Funktionen** in der Programmierung.

### Warum Module?

| Ohne Module                       | Mit Modulen                                  |
| --------------------------------- | -------------------------------------------- |
| Alles in einer riesigen `main.tf` | Logisch aufgeteilt in Ordner                 |
| Copy-Paste für 2. Umgebung        | Modul erneut aufrufen mit anderen Parametern |
| Schwer zu lesen bei 500+ Zeilen   | Jedes Modul hat ~50 Zeilen                   |
| Änderung betrifft alles           | Änderung nur im betroffenen Modul            |

### Aufbau eines Moduls

Jedes Modul folgt dem gleichen Muster – das kennst du schon:

```
modules/networking/
├── main.tf          ← Resources (Was wird erstellt?)
├── variables.tf     ← Inputs (Was muss ich wissen?)
├── outputs.tf       ← Outputs (Was gebe ich zurück?)
└── README.md        ← Dokumentation
```

### Wie wird ein Modul aufgerufen?

```hcl
module "appservice" {
  source = "../../modules/appservice"     # Wo liegt das Modul?

  resource_group_name = "rg-workshop"     # Eingabeparameter setzen
  location            = "westeurope"
  service_plan_name   = "plan-workshop"
  app_name            = "app-workshop"
  ...
}
```

### Root Module vs. Child Module

|                       | Root Module                                              | Child Module                                   |
| --------------------- | -------------------------------------------------------- | ---------------------------------------------- |
| **Wo?**               | `samples/appservice/`, `samples/vm/`, `samples/storage/` | `modules/appservice/`, `modules/compute/`, ... |
| **Aufgabe**           | Orchestriert und verbindet                               | Kapselt eine Aufgabe                           |
| **`terraform apply`** | Wird hier ausgeführt                                     | Wird nur aufgerufen                            |
| **Provider**          | Hier konfiguriert                                        | Erbt vom Root                                  |

---

## Station 9: `modules/networking` – Netzwerk-Modul im Detail

📂 **Öffne:** [`modules/networking/`](modules/networking/)

### Was erstellt dieses Modul?

- Virtual Network mit konfigurierbarem Adressraum
- Beliebig viele Subnets (via `for_each`)
- Network Security Group mit konfigurierbaren Regeln
- NSG ↔ Subnet Zuweisungen

### `for_each` – Mehrere Ressourcen aus einer Map

📄 **Öffne:** [`modules/networking/main.tf`](modules/networking/main.tf)

```hcl
resource "azurerm_subnet" "this" {
  for_each = var.subnet_prefixes          # Map: { "workload" = "10.0.1.0/24", ... }

  name             = "snet-${each.key}"   # each.key = "workload"
  address_prefixes = [each.value]         # each.value = "10.0.1.0/24"
  ...
}
```

- **`for_each`** iteriert über eine Map und erstellt pro Eintrag eine Ressource
- **`each.key`** = der Schlüssel (z.B. `"workload"`)
- **`each.value`** = der Wert (z.B. `"10.0.1.0/24"`)
- **Ergebnis:** `azurerm_subnet.this["workload"]` und `azurerm_subnet.this["management"]`

### Modul-Outputs: Werte nach außen geben

📄 **Öffne:** [`modules/networking/outputs.tf`](modules/networking/outputs.tf)

```hcl
output "subnet_ids" {
  value = { for k, v in azurerm_subnet.this : k => v.id }
}
```

Diese `for`-Expression baut eine neue Map: `{ "workload" = "/subscriptions/...", "management" = "/subscriptions/..." }`

### 💡 Aufgabe

> Schau dir `modules/networking/variables.tf` an. Welche Parameter sind Pflicht (kein `default`)?  
> **Antwort:** `resource_group_name`, `location`, `vnet_name`, `address_space`, `subnet_prefixes`, `nsg_name`

---

## Station 10: `modules/compute` – Compute-Modul im Detail

📂 **Öffne:** [`modules/compute/`](modules/compute/)

### Was erstellt dieses Modul?

- Network Interface Card (NIC)
- Optionale Public IP (via `count`)
- Linux Virtual Machine mit SSH-Key-Authentifizierung

### `count` – Bedingte Ressourcen

📄 **Öffne:** [`modules/compute/main.tf`](modules/compute/main.tf)

```hcl
resource "azurerm_public_ip" "this" {
  count = var.enable_public_ip ? 1 : 0    # 1 = erstellen, 0 = nicht erstellen
  ...
}
```

- **`count = 0`** → Ressource wird nicht erstellt
- **`count = 1`** → Ressource wird erstellt
- **Zugriff:** `azurerm_public_ip.this[0].id` (mit Index!)

### Bedingte Werte (Ternary)

```hcl
public_ip_address_id = var.enable_public_ip ? azurerm_public_ip.this[0].id : null
```

**Syntax:** `bedingung ? wert_wenn_true : wert_wenn_false`

### Komplexe Variable: `object`-Typ

📄 **Öffne:** [`modules/compute/variables.tf`](modules/compute/variables.tf)

```hcl
variable "source_image" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}
```

Der `object`-Typ gruppiert zusammengehörige Werte – wie ein Struct oder eine Klasse.

### 💡 Aufgabe

> Setze `enable_public_ip = true` in `terraform.tfvars`. Welche zusätzlichen Ressourcen wird Terraform erstellen?  
> **Antwort:** Eine `azurerm_public_ip` Ressource, und die NIC wird mit der Public IP verknüpft.

---

## Station 11: `main.tf` – Module aufrufen & verketten

📄 **Öffne:** [`samples/appservice/main.tf`](samples/appservice/main.tf)

Dies ist das **Herzstück** – hier wird die Resource Group erstellt und die Module aufgerufen.

### Resource Group (direkte Ressource)

```hcl
resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags
}
```

### Modul-Aufruf (App Service)

```hcl
module "appservice" {
  source = "../../modules/appservice"

  resource_group_name = azurerm_resource_group.main.name    # ← Referenz auf Resource Group
  location            = azurerm_resource_group.main.location
  service_plan_name   = "plan-${local.name_prefix}"
  app_name            = "app-${local.name_prefix}"
  sku_name            = local.sku_name
  ...
}
```

### Modul-Verkettung (VM-Sample)

Im VM-Sample (`samples/vm/main.tf`) sieht man Verkettung zwischen Modulen:

```
variables.tf             →  main.tf                →  modules/networking/
  var.address_space  ────→    module "networking"   ────→  var.address_space
                               }                   ←────  output "subnet_ids"
                                                     │
                               module "compute" {    │
                                 subnet_id  ←────────┘    modules/compute/
                               }                   ────→  var.subnet_id
```

**Wichtig:** Terraform erkennt automatisch die Abhängigkeit: Das Compute-Modul braucht einen Output vom Networking-Modul → Networking wird zuerst erstellt.

### 💡 Aufgabe

> 1. Öffne `samples/appservice/main.tf` und schau dir den Modul-Aufruf an
> 2. Welche Werte werden aus `locals` berechnet?
> 3. Öffne `samples/vm/main.tf` – wie werden die Module networking und compute verkettet?

---

## Station 12: `outputs.tf` – Ergebnisse ausgeben

📄 **Öffne:** [`samples/appservice/outputs.tf`](samples/appservice/outputs.tf)

### Was sind Outputs?

Outputs zeigen nach `terraform apply` wichtige Informationen an – wie URLs, IDs und Namen.

### Modul-Outputs weiterleiten

Im Root-Modul leitest du Outputs der Child-Module nach außen weiter:

```hcl
output "app_url" {
  description = "URL des App Service – im Browser öffnen!"
  value       = module.appservice.app_url             # ← Output vom App Service Modul
}

output "service_plan_id" {
  description = "ID des App Service Plans"
  value       = module.appservice.service_plan_id     # ← Output vom App Service Modul
}
```

### Outputs abfragen

```bash
terraform output                          # Alle Outputs anzeigen
terraform output app_url                  # Einzelnen Output abfragen
terraform output -json                    # Als JSON (für Skripting)
```

---

## Station 13: Workspaces – Mehrere Umgebungen mit einem Codebase

### Das Problem

Du hast eine funktionierende Dev-Umgebung. Jetzt brauchst du Staging und Prod – mit **dem gleichen Code**, aber anderen Ressourcennamen und ggf. anderen Parametern.

### Was sind Workspaces?

Workspaces sind **benannte Instanzen** deines Terraform-States. Jeder Workspace hat seinen **eigenen State**, aber teilt sich den gleichen Code. Standardmäßig arbeitest du im Workspace `default`.

```
Workspace "default"  →  terraform.tfstate              →  rg-workshop-dev
Workspace "staging"  →  terraform.tfstate.d/staging     →  rg-workshop-staging
Workspace "prod"     →  terraform.tfstate.d/prod        →  rg-workshop-prod
```

### Wie funktioniert das in unserem Projekt?

📄 **Öffne:** [`samples/appservice/locals.tf`](samples/appservice/locals.tf)

```hcl
locals {
  environment = terraform.workspace != "default" ? terraform.workspace : var.environment
  name_prefix = "${var.project_name}-${local.environment}"
}
```

**Logik:** Wenn ein benannter Workspace aktiv ist (z.B. `prod`), wird dieser als Environment verwendet. Im `default` Workspace greift der Wert aus `var.environment`.

### Workspace-Befehle

```bash
cd samples/appservice

terraform workspace list                  # Alle Workspaces anzeigen (* = aktiv)
terraform workspace show                  # Aktuellen Workspace anzeigen

terraform workspace new staging           # Neuen Workspace erstellen & wechseln
terraform workspace new prod              # Weiteren Workspace erstellen

terraform workspace select default        # Zurück zum Default wechseln
terraform workspace select prod           # Zu prod wechseln

terraform workspace delete staging        # Workspace löschen (State muss leer sein)
```

### 💡 Hands-On: Zweite Umgebung erstellen

```bash
cd samples/appservice

# 1. Aktuellen Workspace prüfen
terraform workspace show
# → default

# 2. Neuen Workspace "staging" erstellen
terraform workspace new staging
# → Created and switched to workspace "staging"!

# 3. Plan zeigt: Alle Ressourcen werden NEU erstellt (eigener State!)
terraform plan
# → rg-workshop-staging, vnet-workshop-staging, ...

# 4. Optional: Anwenden
terraform apply

# 5. Zurück zum Default
terraform workspace select default
terraform output
# → Die Default-Ressourcen sind immer noch da (rg-workshop-dev)

# 6. Aufräumen: Staging wieder löschen
terraform workspace select staging
terraform destroy
terraform workspace select default
terraform workspace delete staging
```

### Workspace vs. Ordner-Ansatz

|                             | Workspaces                                      | Getrennte Ordner                             |
| --------------------------- | ----------------------------------------------- | -------------------------------------------- |
| **Code**                    | Einmal, geteilt                                 | Pro Umgebung kopiert oder via Modul-Referenz |
| **State**                   | Automatisch getrennt                            | Natürlich getrennt (eigener Ordner)          |
| **Parameter**               | Gleiche `tfvars` für alle                       | Eigene `tfvars` pro Ordner                   |
| **Unterschiedliche Konfig** | Über `terraform.workspace` in Locals/Conditions | Direkt in den jeweiligen `tfvars`            |
| **Ideal für**               | Gleiche Infra, nur anderer Name/Tags            | Stark abweichende Infra pro Umgebung         |

### Fortgeschritten: Unterschiedliche Parameter pro Workspace

Für unterschiedliche SKUs oder Skalierung pro Environment kannst du Lookup-Maps nutzen:

```hcl
locals {
  vm_sizes = {
    dev     = "Standard_B2s"
    staging = "Standard_B2s"
    prod    = "Standard_D4s_v5"
  }

  vm_size = lookup(local.vm_sizes, local.environment, "Standard_B2s")
}
```

---

## Station 14: Der Terraform Workflow

### Das Grundprinzip: Write → Plan → Apply

```
    ┌──────────┐     ┌──────────┐     ┌──────────┐
    │  WRITE   │ ──→ │   PLAN   │ ──→ │  APPLY   │
    │ .tf Code │     │ Dry-Run  │     │ Ausführen│
    └──────────┘     └──────────┘     └──────────┘
         ↑                                  │
         └──────────────────────────────────┘
                    Iteration
```

### Schritt 1: `terraform init`

```bash
cd samples/appservice
terraform init
```

- Lädt den Azure Provider herunter
- Registriert die lokalen Module aus `../../modules/`
- Erstellt das `.terraform/` Verzeichnis
- Erstellt die `.terraform.lock.hcl` (Lock-Datei für Provider-Versionen)
- **Muss einmal pro Projekt ausgeführt werden** (und nach Provider- oder Modul-Änderungen)

### Schritt 2: `terraform validate`

```bash
terraform validate
```

- Prüft die **Syntax** der `.tf`-Dateien (inkl. aller Module)
- Erkennt Fehler wie fehlende Referenzen oder falsche Typen
- **Kontaktiert Azure nicht** – rein lokale Prüfung

### Schritt 3: `terraform plan`

```bash
terraform plan
```

- Vergleicht den **Code** (gewünschter Zustand) mit dem **State** (aktueller Zustand)
- Zeigt an, was **erstellt**, **geändert** oder **gelöscht** werden würde
- **Ändert nichts** – nur ein Dry-Run

**Plan-Ausgabe lesen:**

```
# azurerm_resource_group.main will be created
+ resource "azurerm_resource_group" "main" {
    + name     = "rg-workshop-dev"          # + = wird erstellt
    + location = "westeurope"
  }

# module.networking.azurerm_virtual_network.this will be created
+ resource "azurerm_virtual_network" "this" {       # Beachte: module.networking. Prefix!
    + name          = "vnet-workshop-dev"
    + address_space = ["10.0.0.0/16"]
  }
```

| Symbol | Bedeutung                                |
| ------ | ---------------------------------------- |
| `+`    | Wird erstellt (create)                   |
| `~`    | Wird geändert (update in-place)          |
| `-`    | Wird gelöscht (destroy)                  |
| `-/+`  | Wird gelöscht und neu erstellt (replace) |

### Schritt 4: `terraform apply`

```bash
terraform apply
```

- Führt die Änderungen aus dem Plan **tatsächlich durch**
- Fragt vorher nach Bestätigung (`yes`)
- Aktualisiert den **State** nach erfolgreicher Ausführung

### Schritt 5: `terraform destroy`

```bash
terraform destroy
```

- Löscht **alle** von Terraform verwalteten Ressourcen
- Fragt vorher nach Bestätigung
- **Vorsicht:** Nicht versehentlich in Produktion ausführen!

### 💡 Hands-On: Der komplette Workflow

```bash
# 1. Azure Login
az login
az account set --subscription "$(grep subscription_id terraform.tfvars | cut -d'"' -f2)"

# 2. In das Sample-Verzeichnis wechseln
cd samples/appservice

# 3. Initialisieren
terraform init

# 4. Validieren
terraform validate

# 5. Planen
terraform plan

# 6. Anwenden (nach Prüfung des Plans)
terraform apply

# 7. Outputs anzeigen
terraform output

# 8. Im Azure Portal überprüfen
# → https://portal.azure.com → Resource Groups → rg-workshop-dev

# 9. Eine Änderung machen: Setze enable_monitoring = true in terraform.tfvars
# Dann:
terraform plan     # Zeigt die Änderung (Log Analytics + App Insights werden erstellt)
terraform apply    # Führt sie durch

# 10. Aufräumen
terraform destroy
```

---

## Station 15: State & Backend

### Was ist der Terraform State?

Der State ist eine **JSON-Datei** (`terraform.tfstate`), die den aktuellen Zustand deiner Infrastruktur speichert. Terraform vergleicht Code ↔ State, um zu wissen, was sich geändert hat.

### Lokaler vs. Remote State

|                | Lokal                                  | Remote (Azure Storage)               |
| -------------- | -------------------------------------- | ------------------------------------ |
| **Datei**      | `terraform.tfstate` auf deinem Rechner | In Azure Blob Storage                |
| **Teamarbeit** | Problematisch (Konflikte)              | Perfekt (zentral)                    |
| **Locking**    | Nein                                   | Ja (verhindert parallele Änderungen) |
| **Backup**     | Manuell                                | Automatisch (Blob Versionierung)     |

### Remote Backend einrichten

📄 **Beispiel:** `backend.tf` kann in jedem Sample-Ordner angelegt werden

```bash
# 1. Storage Account für State erstellen (einmalig)
az group create --name rg-terraform-state --location westeurope
az storage account create \
  --name stterraformstate \
  --resource-group rg-terraform-state \
  --sku Standard_LRS \
  --encryption-services blob
az storage container create \
  --name tfstate \
  --account-name stterraformstate

# 2. backend.tf.example → backend.tf kopieren und anpassen
cp backend.tf.example backend.tf

# 3. Terraform neu initialisieren (migriert den State)
terraform init -migrate-state
```

### State-Befehle

```bash
terraform state list                                         # Alle verwalteten Ressourcen
terraform state show azurerm_resource_group.main             # Details einer Ressource
terraform state show module.networking.azurerm_subnet.this   # Ressource in einem Modul
```

---

## Station 16: Aufräumen

```bash
cd samples/appservice

# Alle Ressourcen löschen
terraform destroy

# Bestätigen mit: yes
```

**Überprüfe im Azure Portal**, dass die Resource Group `rg-workshop-dev` gelöscht wurde.

---

## 🎯 Zusammenfassung

Du hast gelernt:

1. ✅ **Was Terraform ist** und warum IaC besser als manuelles Klicken ist
2. ✅ **Wie Dateien organisiert werden** (versions, providers, variables, locals, data)
3. ✅ **Variables & Locals** – Konfiguration flexibel und DRY halten
4. ✅ **Data Sources** – Bestehende Informationen lesen
5. ✅ **Module** – Wiederverwendbare Bausteine mit eigenen Variables, Resources und Outputs
6. ✅ **Modul-Verkettung** – Outputs eines Moduls als Inputs für ein anderes nutzen
7. ✅ **`for_each` & `count`** – Dynamische und bedingte Ressourcen
8. ✅ **Outputs** – Ergebnisse aus Modulen nach außen weiterreichen
9. ✅ **Workspaces** – Mehrere Umgebungen (dev/staging/prod) mit einem Codebase
10. ✅ **Der Workflow** – init → validate → plan → apply → destroy
11. ✅ **State** – Warum er wichtig ist und wie Remote State funktioniert

---

## 🔮 Nächste Schritte

- **Remote Module:** Module aus Git-Repos oder der Terraform Registry nutzen
- **CI/CD:** Terraform in eine Pipeline integrieren (GitHub Actions, Azure DevOps)
- **Policy as Code:** Richtlinien mit Azure Policy oder Sentinel durchsetzen
- **Import:** Bestehende Azure-Ressourcen in Terraform importieren (`terraform import`)
