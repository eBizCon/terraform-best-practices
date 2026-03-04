# 🏗️ Terraform Azure Workshop – Best Practice Beispielprojekt

Dieses Repository dient als **Lern- und Referenzprojekt** für den Azure Cloud Migration Workshop. Es enthält **wiederverwendbare Module** und **eigenständige Samples**, die verschiedene Azure-Szenarien abdecken.

> **Zielgruppe:** Sysadmins mit wenig bis keiner IaC-Erfahrung

---

## 📋 Drei Szenarien

Jedes Sample ist **eigenständig lauffähig** – einfach in den Ordner wechseln und `terraform apply`.

```
⚡ samples/quickstart/      Alles in einer Datei – minimaler Einstieg
🌐 samples/appservice/     App Service Plan + Linux Web App + Monitoring + Autoscaling (Zielbild)
🖥️  samples/vm/             Virtual Network + NSG + Linux VM
📦 samples/storage/         Storage Account + Blob Container
```

---

## 🗂️ Projektstruktur

```
tf-best-practice/
├── 📄 README.md                         ← Du bist hier
├── 📄 WORKSHOP.md                       ← Schritt-für-Schritt Workshop-Anleitung
├── 📄 AUFGABE.md                        ← Hackathon-Aufgabenstellung
├── 📄 CHEATSHEET.md                     ← Terraform CLI Kurzreferenz
├── 📄 .gitignore
│
├── 📂 modules/                          ← Wiederverwendbare Terraform-Module
│   ├── 📂 appservice/                   ← Service Plan, Web App, Monitoring, Autoscaling
│   │   ├── main.tf / variables.tf / outputs.tf / README.md
│   ├── 📂 networking/                   ← VNet, Subnets, NSG, Rules
│   │   ├── main.tf / variables.tf / outputs.tf / README.md
│   ├── 📂 compute/                      ← NIC, Public IP, Linux VM
│   │   ├── main.tf / variables.tf / outputs.tf / README.md
│   └── 📂 storage/                      ← Storage Account, Blob Container
│       ├── main.tf / variables.tf / outputs.tf / README.md
│
└── 📂 samples/                          ← Eigenständige Beispiel-Konfigurationen
    ├── 📂 quickstart/                   ← Minimaler Einstieg: alles in einer Datei
    │   ├── main.tf                      ← Provider + Variablen + Ressourcen + Outputs
    │   └── terraform.tfvars.example
    ├── 📂 appservice/                   ← Zielbild: sauber strukturiert + Module
    │   ├── versions.tf / providers.tf
    │   ├── variables.tf / locals.tf
    │   ├── main.tf / outputs.tf
    │   └── terraform.tfvars.example
    ├── 📂 vm/                           ← cd hier → terraform apply → VM läuft
    │   ├── versions.tf / providers.tf
    │   ├── variables.tf / locals.tf
    │   ├── main.tf / outputs.tf
    │   └── terraform.tfvars.example
    └── 📂 storage/                      ← cd hier → terraform apply → Storage läuft
        ├── versions.tf / providers.tf
        ├── variables.tf / locals.tf
        ├── main.tf / outputs.tf
        └── terraform.tfvars.example
```

---

## 🧭 Roter Faden – Lesereihenfolge

Am besten mit dem **Quickstart** starten und dann zum **App Service Sample** übergehen.

### Teil 1: Grundlagen (am Beispiel `samples/appservice/`)

| #   | Datei                      | Konzept                 | Beschreibung                                      |
| --- | -------------------------- | ----------------------- | ------------------------------------------------- |
| 1   | `versions.tf`              | **Version Constraints** | Terraform- und Provider-Versionen festlegen       |
| 2   | `providers.tf`             | **Provider**            | Verbindung zu Azure herstellen                    |
| 3   | `variables.tf`             | **Input Variables**     | Eingabeparameter mit Typen, Defaults, Validierung |
| 4   | `terraform.tfvars.example` | **Variable Values**     | Konkrete Werte als Vorlage                        |
| 5   | `locals.tf`                | **Locals**              | Berechnete Werte: Naming, Tags, Workspace-Logik   |

### Teil 2: Module (wiederverwendbare Bausteine)

| #   | Modul                                        | Beschreibung                                   | Genutzt in            |
| --- | -------------------------------------------- | ---------------------------------------------- | --------------------- |
| 6   | [`modules/appservice/`](modules/appservice/) | Service Plan, Web App, Monitoring, Autoscaling | `samples/appservice/` |
| 7   | [`modules/networking/`](modules/networking/) | VNet, Subnets, NSG, Rules                      | `samples/vm/`         |
| 8   | [`modules/compute/`](modules/compute/)       | VM, NIC, Public IP                             | `samples/vm/`         |
| 9   | [`modules/storage/`](modules/storage/)       | Storage Account, Blob Container                | `samples/storage/`    |

### Teil 3: Orchestrierung

| #   | Datei        | Konzept           | Beschreibung                               |
| --- | ------------ | ----------------- | ------------------------------------------ |
| 10  | `main.tf`    | **Modul-Aufrufe** | Resource Group erstellen + Module aufrufen |
| 11  | `outputs.tf` | **Outputs**       | Ergebnisse nach außen weiterreichen        |

---

## 🔑 Konzepte im Detail

### Version Constraints (`versions.tf`)

- **Warum?** Stellt sicher, dass alle im Team die gleiche Terraform-Version nutzen
- **Best Practice:** `~>` Operator erlaubt Patch-Updates, verhindert Breaking Changes
- **Beispiel:** `~> 4.14` erlaubt `4.14.x` bis `4.99.x`, aber nicht `5.0`

### Provider (`providers.tf`)

- **Was ist ein Provider?** Ein Plugin, das Terraform mit einer Cloud-Plattform verbindet
- **Subscription ID:** Bestimmt, in welcher Azure-Subscription die Ressourcen landen

### Variables (`variables.tf`)

- **Typen:** `string`, `number`, `bool`, `list`, `map` – Terraform ist typisiert
- **Validation:** Eigene Regeln, die ungültige Eingaben verhindern (z.B. nur `dev/staging/prod`)
- **Sensitive:** Markiert Werte, die nicht in Logs erscheinen sollen (z.B. SSH-Keys)
- **Default:** Optionaler Standardwert – Variable wird zum optionalen Parameter

### Variable Values (`terraform.tfvars`)

- **Automatisch geladen:** Terraform lädt `terraform.tfvars` automatisch
- **Nicht ins Git!** Enthält oft sensible Daten → in `.gitignore` aufgenommen
- **Alternative:** `terraform.tfvars.example` als Vorlage ins Git einchecken

### Locals (`locals.tf`)

- **Naming-Konvention:** `${project}-${environment}` als Prefix für alle Ressourcen
- **Tag-Merging:** Standard-Tags + benutzerdefinierte Tags zusammenführen
- **Workspace-Logik:** `terraform.workspace` überschreibt das Environment

### Module (`modules/`)

- **Was ist ein Modul?** Ein wiederverwendbarer Baustein aus `main.tf` + `variables.tf` + `outputs.tf`
- **Warum Module?** Code nur einmal schreiben, mehrfach verwenden (z.B. gleiche VM in dev & prod)
- **Aufbau:** Jedes Modul hat eigene Variables (Eingabe), Resources (Logik) und Outputs (Ausgabe)
- **Aufruf:** `module "name" { source = "../../modules/..." }` in einem Sample

### Modul-Aufrufe & Verkettung (`main.tf`)

- **Verkettung:** Module geben Werte als Outputs zurück, die andere Module als Input nutzen
- **Beispiel:** `module.networking.subnet_ids["workload"]` → wird an `module.compute.subnet_id` übergeben
- **Root Outputs:** Leiten Modul-Outputs nach außen weiter (z.B. App URL, VM IP)

---

## 🚀 Schnellstart

### Voraussetzungen

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.9
- [Azure CLI](https://learn.microsoft.com/de-de/cli/azure/install-azure-cli) >= 2.60
- Eine Azure Subscription
- Ein SSH-Schlüsselpaar (nur für VM-Sample)

### Quickstart: App Service in 2 Minuten

```bash
# 1. Bei Azure anmelden
az login
az account set --subscription "DEINE-SUBSCRIPTION-ID"

# 2. In das Quickstart-Verzeichnis wechseln
cd samples/quickstart

# 3. Konfiguration vorbereiten
cp terraform.tfvars.example terraform.tfvars
# → terraform.tfvars bearbeiten: subscription_id eintragen

# 4. Terraform initialisieren
terraform init

# 5. Konfiguration prüfen
terraform validate

# 6. Änderungen anzeigen (Dry-Run)
terraform plan

# 7. Infrastruktur erstellen
terraform apply

# 8. App im Browser öffnen
terraform output app_url

# 9. Infrastruktur wieder abbauen
terraform destroy
```

### Andere Samples

```bash
cd samples/appservice  # Zielbild: strukturiert + modular
cd samples/vm          # VM im VNet
cd samples/storage     # Storage Account
```

---

## 📖 Workshop-Materialien

| Dokument                                                     | Beschreibung                                      |
| ------------------------------------------------------------ | ------------------------------------------------- |
| [WORKSHOP.md](WORKSHOP.md)                                   | Schritt-für-Schritt Anleitung durch alle Konzepte |
| [AUFGABE.md](AUFGABE.md)                                     | 🚀 Hackathon-Aufgabe: Azure App Service deployen  |
| [CHEATSHEET.md](CHEATSHEET.md)                               | Terraform CLI Befehlsreferenz                     |
| [modules/appservice/README.md](modules/appservice/README.md) | Doku des App Service Moduls                       |
| [modules/networking/README.md](modules/networking/README.md) | Doku des Networking-Moduls                        |
| [modules/compute/README.md](modules/compute/README.md)       | Doku des Compute-Moduls                           |
| [modules/storage/README.md](modules/storage/README.md)       | Doku des Storage-Moduls                           |

---

## 📁 Terraform Konzept-Glossar

| Begriff          | Erklärung                                                                                         |
| ---------------- | ------------------------------------------------------------------------------------------------- |
| **State**        | Terraform speichert den aktuellen Zustand der Infrastruktur in einer Datei (`terraform.tfstate`)  |
| **Plan**         | Vergleicht den gewünschten Zustand (Code) mit dem aktuellen Zustand (State) und zeigt Änderungen  |
| **Apply**        | Führt die geplanten Änderungen tatsächlich durch                                                  |
| **Provider**     | Plugin, das Terraform mit einer Plattform verbindet (z.B. Azure, AWS, GitHub)                     |
| **Resource**     | Ein Infrastruktur-Objekt, das Terraform verwaltet (z.B. VM, Netzwerk)                             |
| **Data Source**  | Liest bestehende Informationen aus, ohne sie zu verändern                                         |
| **Variable**     | Eingabeparameter, der die Konfiguration flexibel macht                                            |
| **Output**       | Ausgabewert, der nach dem Deployment angezeigt wird                                               |
| **Local**        | Berechneter Zwischenwert innerhalb der Konfiguration                                              |
| **Module**       | Wiederverwendbarer Baustein aus mehreren Ressourcen (`main.tf` + `variables.tf` + `outputs.tf`)   |
| **Root Module**  | Die Konfiguration, in der `terraform apply` ausgeführt wird (hier: `samples/*`)                   |
| **Child Module** | Ein Modul, das von einem anderen Modul aufgerufen wird (hier: `modules/*`)                        |
| **Workspace**    | Benannte Instanz des States – ermöglicht mehrere Umgebungen (dev/staging/prod) mit einem Codebase |
| **Backend**      | Speicherort für den Terraform State (lokal oder remote)                                           |

---

## ⚠️ Hinweise

- **Kosten:** Die erstellten Ressourcen verursachen Azure-Kosten. Vergiss nicht, `terraform destroy` auszuführen!
- **SSH-Key:** Der private SSH-Key darf niemals ins Git Repository eingecheckt werden (nur bei VM-Sample relevant)
- **Subscription ID:** Ersetze den Platzhalter in `terraform.tfvars` durch deine echte Subscription ID
- **Arbeitsverzeichnis:** Alle `terraform`-Befehle im jeweiligen `samples/`-Unterordner ausführen
- **Produktion:** Dieses Beispiel ist für Lernzwecke – für Produktionsumgebungen sind zusätzliche Sicherheitsmaßnahmen nötig
