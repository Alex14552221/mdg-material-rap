# MDG Material Master — ABAP RAP on BTP

SAP Master Data Governance (MDG) Material Master simulation using **ABAP RESTful Application Programming (RAP)** on SAP BTP Trial.

## Overview

This project implements a Material Master management application that demonstrates:

- **ABAP RAP Managed Scenario** with full CRUD operations
- **Draft Handling** (simulates MDG Change Request staging)
- **Validations** (Description, Material Type, Weight consistency)
- **Determinations** (Auto-numbering, Default Status)
- **Actions** (Approve / Reject workflow)
- **OData V4 Service** with Fiori Elements UI annotations
- **Fiori Elements List Report + Object Page** (auto-generated)

## Data Model

| Field | Description | Example |
|---|---|---|
| MatNumber | Material Number (auto-generated) | MAT-000001 |
| Description | Material Description | Steel Plate 10mm |
| MatType | Material Type | ROH, HALB, FERT, HAWA, DIEN, NLAG |
| MatGroup | Material Group | 001, 002, ... |
| BaseUom | Base Unit of Measure | ST, KG, M, L |
| IndustrySector | Industry Sector | M (Mechanical), C (Chemical) |
| Plant | Plant | 1000, 1100, 1200 |
| StorageLoc | Storage Location | 0001, 0002 |
| PurchasingGroup | Purchasing Group | 001, 002 |
| GrossWeight | Gross Weight | 12.50 |
| NetWeight | Net Weight | 10.00 |
| WeightUnit | Weight Unit | KG, G, T |
| ApprovalStatus | Approval Status | D (Draft), A (Approved), R (Rejected) |

## Prerequisites

1. **SAP BTP Trial Account** with ABAP Environment (abap-trial)
2. **Eclipse IDE** with ADT Plugin installed
3. **Cloud Foundry CLI** (cf) logged in

## Setup Instructions

### 1. Provision ABAP Environment (if not done)

```bash
cf create-service abap-trial shared default_abap-trial \
  -c '{"email":"your-email@example.com"}'

# Wait ~15 minutes for provisioning
cf create-service-key default_abap-trial default_key
cf service-key default_abap-trial default_key
```

### 2. Install ADT Plugin in Eclipse

1. Eclipse > Help > Install New Software
2. Add URL: `https://tools.hana.ondemand.com/latest`
3. Select "ABAP Development Tools" > Install > Restart Eclipse

### 3. Connect Eclipse to ABAP Environment

1. File > New > ABAP Cloud Project
2. Select "SAP BTP ABAP Environment"
3. Paste the Service Key JSON from step 1
4. Complete the wizard

### 4. Import via abapGit

1. In Eclipse: Window > Show View > Other > abapGit Repositories
2. Click "+" to add repository
3. Enter this repository URL
4. Select target package `ZMDG_MATERIAL` (create if needed)
5. Pull and activate all objects

### 5. Alternative: Manual Object Creation

If abapGit is not available, create objects manually in Eclipse ADT:
1. Create package `ZMDG_MATERIAL`
2. Create each object (table, CDS views, behavior definitions, etc.)
3. Copy source code from the `src/` folder files (`.asddls`, `.asbdef`, `.abap` etc.)

### 6. Publish Service Binding

1. Open `ZSB_MATERIAL_V4` in Eclipse
2. Click **Publish**
3. Click **Preview** to open Fiori Elements app

### 7. Generate Test Data

1. Open `ZCL_MAT_GENERATE_DATA` in Eclipse
2. Press F9 to execute
3. 6 sample materials will be created

## RAP Architecture

```
┌─────────────────────────────────┐
│   Fiori Elements UI (Browser)   │
├─────────────────────────────────┤
│   OData V4 Service Binding      │  ZSB_MATERIAL_V4
│   Service Definition            │  ZSD_MATERIAL
├─────────────────────────────────┤
│   Projection Layer              │
│   CDS View (Consumption)       │  ZC_Material
│   Behavior Projection           │  ZC_Material (Projection)
│   Metadata Extension            │  ZC_Material (UI Annotations)
├─────────────────────────────────┤
│   Interface Layer               │
│   CDS View (Interface)         │  ZI_Material
│   Behavior Definition           │  ZI_Material (managed, draft)
│   Behavior Implementation       │  ZBP_I_Material
├─────────────────────────────────┤
│   Database Table                │  ZMAT_MASTER
└─────────────────────────────────┘
```

## Skills Demonstrated

- ABAP RESTful Application Programming (RAP)
- Core Data Services (CDS) with Annotations
- OData V4 Service Exposure
- Fiori Elements (List Report + Object Page)
- Draft Handling & Change Request Simulation
- Business Validations & Determinations
- Status Workflow with Actions

## Author

Alexander Zankl — SAP Consultant & IT/KI-Berater
[pixelforge-systems.com](https://pixelforge-systems.com)
