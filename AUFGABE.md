# 🚀 Terraform Hackathon – Azure App Service

## Ziel

Deployt einen **Azure App Service** mittels Terraform möglichst produktivnah. Nutzt die Konzepte aus dem Workshop (Variablen, Locals, Module, Outputs, ...) und baut eure Lösung Schritt für Schritt aus.

> **Wichtig:** Es geht um **Infrastruktur**, nicht um die App selbst.
> Nutzt ein fertiges Container-Image wie `mcr.microsoft.com/k8se/quickstart:latest`.

---

## Rahmenbedingungen

- Alle Ressourcen in **eurer Ressourcengruppe** anlegen
- Günstiger Kostenplan verwenden (Empfehlung: **B1**)
- Alles **ausschließlich über Terraform** – das Azure Portal dient nur zur Kontrolle
- Orientiert euch an der Projektstruktur aus dem Workshop (`samples/`, `modules/`)
- **Referenzlösung:** `samples/appservice/` zeigt eine vollständige Implementierung

---

## Teil 1: Grundlagen – Die App live bringen

Fangt klein an. Baut die **minimale Infrastruktur**, damit eure App über das Internet erreichbar ist.

### Benötigte Ressourcen

```
Ressourcengruppe
└── App Service Plan (B1)
    └── App Service (Linux Container)
        → Image: mcr.microsoft.com/k8se/quickstart:latest
```

### Checkliste

- [ ] `azurerm_resource_group` – Ressourcengruppe erstellen
- [ ] `azurerm_service_plan` – App Service Plan mit SKU **B1** erstellen
- [ ] `azurerm_linux_web_app` – App Service mit Container-Image deployen
- [ ] App im Browser aufrufen: `https://<app-name>.azurewebsites.net`

### Tipps

- Der App Service Plan braucht `os_type = "Linux"` und `sku_name = "B1"`
- Beim App Service die `site_config` mit `application_stack` konfigurieren:
  ```hcl
  site_config {
    application_stack {
      docker_image_name = "mcr.microsoft.com/k8se/quickstart:latest"
    }
  }
  ```
- Nutzt `terraform output` um euch die URL der App ausgeben zu lassen

---

## Teil 2: Features – So viel wie möglich implementieren

Ab hier seid ihr völlig frei. Implementiert so viele Features wie möglich, um komfortabel mit Terraform zu werden. Hier sind Ideen – sortiert nach Schwierigkeit:

### ⭐ Einstieg

- [ ] **Variablen nutzen:** Region, App-Name, SKU, Container-Image als Variablen definieren
- [ ] **Outputs:** App-URL, Resource Group Name, App Service Plan ID ausgeben
- [ ] **Tags:** Einheitliche Tags auf alle Ressourcen (`ManagedBy = "Terraform"`, Environment, ...)
- [ ] **TLS 1.3 erzwingen:** `minimum_tls_version = "1.3"` in der `site_config`

### ⭐⭐ Fortgeschritten

- [ ] **Health Check:** Konfiguriert einen Health Check Pfad für den App Service
  ```hcl
  site_config {
    health_check_path = "/healthz"
  }
  ```
- [ ] **Monitoring:** Log Analytics Workspace + Application Insights erstellen und an den App Service anbinden
  - `azurerm_log_analytics_workspace`
  - `azurerm_application_insights`
  - Connection String als App Setting setzen
- [ ] **Autoscaling:** `azurerm_monitor_autoscale_setting` konfigurieren (z.B. bei CPU > 70% hochskalieren)
- [ ] **IP-Restriction / Firewall:** Eigene Public IP sperren und testen, ob der App Service nicht mehr erreichbar ist
  ```hcl
  site_config {
    ip_restriction {
      ip_address = "DEINE.IP.ADRESSE/32"
      action     = "Deny"
    }
  }
  ```

### ⭐⭐⭐ Profi

- [ ] **Environments (dev/prod):** Zwei Umgebungen mit unterschiedlichen Parametern
  - **Option A:** Zwei Ordner (`environments/dev/`, `environments/prod/`) die ein gemeinsames Modul aus `modules/` referenzieren
  - **Option B:** Terraform Workspaces (`terraform workspace new dev` / `terraform workspace new prod`)
  - Unterschiedliche Parameter pro Environment:
    - Environment im Ressourcennamen (`app-workshop-dev` vs. `app-workshop-prod`)
    - Andere SKU (dev: `B1`, prod: `S1`)
    - Anderes Scaling (dev: 1 Instanz, prod: 2-5 Instanzen mit Autoscaling)
- [ ] **Remote State:** Terraform State in einem Azure Storage Account ablegen
  - Storage Account vorher per Portal, CLI oder (Bonus) per Bicep erstellen
  - Backend-Konfiguration in `backend.tf` eintragen
  - `terraform init -migrate-state` ausführen
- [ ] **Eigenes Modul:** App Service + Plan + Monitoring als wiederverwendbares Modul kapseln

---

## Hilfreiche Ressourcen

| Ressource                             | Link                                                                                                      |
| ------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| **azurerm_service_plan**              | https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/service_plan              |
| **azurerm_linux_web_app**             | https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_web_app             |
| **azurerm_application_insights**      | https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_insights      |
| **azurerm_monitor_autoscale_setting** | https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_autoscale_setting |
| **azurerm_log_analytics_workspace**   | https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/log_analytics_workspace   |
| **Terraform Azure Backend**           | https://developer.hashicorp.com/terraform/language/backend/azurerm                                        |

---

## Bewertungskriterien

Es gibt keine "richtige" Lösung – es geht darum, Terraform hands-on zu erleben. Achtet auf:

- **Funktioniert es?** App ist über das Internet erreichbar
- **Ist es sauber?** Variablen, Locals, Naming-Konventionen, Tags
- **Ist es modular?** Wiederverwendbare Struktur (Module, Environments)
- **Ist es dokumentiert?** Outputs, README, nachvollziehbare Struktur
- **Wie weit seid ihr gekommen?** Je mehr Features, desto besser

---

## Quick-Start Template

Falls ihr nicht bei Null anfangen wollt, hier ein Startpunkt:

```hcl
# versions.tf
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.14"
    }
  }
}

# providers.tf
provider "azurerm" {
  subscription_id = var.subscription_id
  features {}
}

# variables.tf
variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
  default     = "westeurope"
}

variable "project_name" {
  description = "Projektname für Ressourcen-Benennung"
  type        = string
  default     = "hackathon"
}

# main.tf
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project_name}"
  location = var.location
}

# TODO: App Service Plan erstellen
# TODO: App Service erstellen

# outputs.tf
output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

# TODO: App Service URL ausgeben
```

**Viel Erfolg! 🎯**
