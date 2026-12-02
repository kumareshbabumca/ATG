# Telecom Product Catalog Data Model

Industry-aligned catalog design for **Plans**, **Devices**, **Services**, and **Equipment**, based on TM Forum Open APIs and SID (Shared Information/Data Model):

| Layer | Standard | Role |
| --- | --- | --- |
| Commercial / sellable | **TMF620** Product Catalog | What customers buy (offerings, prices, terms, bundles) |
| Service capability | **TMF633** Service Catalog | What is delivered as a service (CFS / RFS) |
| Resource / inventory | **TMF634** Resource Catalog | Physical & logical resources (devices, CPE, SIMs, ports) |

Related runtime APIs (not modeled as catalog tables here, but consume this model):

- **TMF622** Product Ordering
- **TMF679** Product Offering Qualification (eligibility)
- **TMF760** Product Configuration

---

## Design principles

1. **Separate commercial from technical** — never put price, channel, or promo on a specification.
2. **Reuse specifications** — one `ProductSpecification` can power many `ProductOffering`s.
3. **Decompose for fulfillment** — Offering → Product Spec → Service Spec (CFS → RFS) → Resource Spec.
4. **Rules are first-class** — eligibility and compatibility live outside priced entities.
5. **Characteristics over columns** — prefer characteristic / characteristic-value over hard-coded attributes for variants (speed tiers, colors, storage).

---

## Entity map for telecom

| Business concept | Catalog entity | Typical `@type` / subtype |
| --- | --- | --- |
| **Plan** (mobile / broadband / TV package) | `ProductOffering` (+ optional bundle) + `ProductSpecification` | `PlanProductSpecification` |
| **Service** (voice, data, SMS, IPTV, VoIP) | `ServiceSpecification` | `CustomerFacingServiceSpecification` / `ResourceFacingServiceSpecification` |
| **Device** (handset, tablet, wearable) | `ProductSpecification` + `PhysicalResourceSpecification` | `DeviceProductSpecification` / `PhysicalResourceSpecification` |
| **Equipment** (router, ONT, STB, modem) | `ProductSpecification` + `PhysicalResourceSpecification` | `EquipmentProductSpecification` / `PhysicalResourceSpecification` |
| Add-on / feature | `ProductOffering` (`isSellable` often false) | Add-on offering referencing feature characteristics |
| SIM / MSISDN / IP | Logical resource | `LogicalResourceSpecification` |

---

## Layered architecture

```
┌─────────────────────────────────────────────────────────────┐
│  PRODUCT CATALOG (TMF620)                                   │
│  Catalog → Category → ProductOffering → ProductOfferingPrice│
│                         │                                   │
│                         ▼                                   │
│               ProductSpecification                          │
│               (characteristics, relationships)              │
└───────────────┬───────────────────────────┬─────────────────┘
                │                           │
                ▼                           ▼
┌───────────────────────────┐   ┌──────────────────────────────┐
│ SERVICE CATALOG (TMF633)  │   │ RESOURCE CATALOG (TMF634)    │
│ ServiceCandidate          │   │ ResourceCandidate            │
│ ServiceSpecification      │   │ ResourceSpecification        │
│  ├─ CFS (customer-facing) │   │  ├─ Physical (device/equip)   │
│  └─ RFS (resource-facing)─┼──▶│  └─ Logical (SIM, number, IP)│
└───────────────────────────┘   └──────────────────────────────┘
```

---

## Core entities

### 1. Catalog & Category

- **Catalog** — named collection of candidates/offerings (e.g. `Consumer Mobile 2026`, `Enterprise Fixed`).
- **Category** — navigation/grouping tree (`Mobile Plans`, `Handsets`, `Home Broadband`, `CPE`). Categories nest; offerings and candidates hang off categories.

### 2. ProductSpecification (technical blueprint)

Unpriced template of *what* the product is.

| Field | Purpose |
| --- | --- |
| `id`, `name`, `brand`, `version` | Identity |
| `lifecycleStatus`, `validFor` | Lifecycle |
| `isBundle` | Spec composition |
| `productSpecCharacteristic[]` | Configurable/technical attributes |
| `productSpecificationRelationship[]` | migrationOf, substitutionOf, dependencyOf, exclusivity |
| `serviceSpecification[]` | Realization via CFS |
| `resourceSpecification[]` | Realization via resources (devices/equipment) |
| `@type` | Discriminator: Plan / Device / Equipment / ServiceProduct |

**Telecom characteristics examples**

| Spec type | Characteristics |
| --- | --- |
| Plan | `dataAllowanceGB`, `voiceMinutes`, `smsCount`, `throttleSpeedMbps`, `networkGeneration` (`4G`/`5G`), `roamingZone` |
| Device | `brand`, `model`, `storageGB`, `color`, `os`, `imeiType`, `simSlots`, `bands` |
| Equipment | `vendor`, `model`, `partNumber`, `wifiStandard`, `wanType`, `ports`, `powerConsumptionW` |
| Service | `qosClass`, `latencyMs`, `availabilityPct`, `technology` (`FTTH`, `DOCSIS`, `5G-SA`) |

### 3. ProductOffering (sellable commercial view)

What sales channels present and order.

| Field | Purpose |
| --- | --- |
| `productSpecification` | Link to technical blueprint |
| `isBundle`, `bundledProductOffering[]` | Fixed / configurable bundles |
| `bundledProductOfferingOption` | Cardinality (`numberRelOfferLowerLimit` / `UpperLimit`, default) |
| `isSellable` | Standalone vs component-only |
| `channel[]`, `marketSegment[]`, `place[]` | Where/who can buy |
| `productOfferingPrice[]` | OTC / MRC / usage |
| `productOfferingTerm[]` | Contract length, notice period |
| `prodSpecCharValueUse[]` | Restrict characteristic values for this offer |
| `lifecycleStatus`, `validFor`, `version` | Offer lifecycle |

### 4. ProductOfferingPrice

| Field | Purpose |
| --- | --- |
| `priceType` | `oneTime`, `recurring`, `usage`, `discount` |
| `recurringChargePeriodType` | `month`, `year`, … |
| `price.unit` / `price.value` | Money |
| `unitOfMeasure` | For usage (MB, minute) |
| `priceAlteration[]` | Discounts, tax, overrides |
| `constraint[]` / `validFor` | Conditional / time-boxed prices |

### 5. ServiceSpecification (TMF633)

- **CFS** — customer-visible capability (`Mobile Voice CFS`, `Broadband Access CFS`).
- **RFS** — network/platform realization (`IMS Voice RFS`, `OLT Port RFS`); references required `ResourceSpecification`s.
- Features via `featureSpecification[]`; QoS via `serviceLevelSpecification`.

### 6. ResourceSpecification (TMF634)

- **Physical** — `vendor`, `model`, `part`, `sku` (handsets, routers, STBs).
- **Logical** — SIM profile, MSISDN range class, public IP, VLAN.
- Characteristics and feature specs describe inventory constraints.

### 7. Rules (first-class)

| Rule type | Examples |
| --- | --- |
| **Eligibility** | Segment = Consumer, region = KA, channel = App, credit score ≥ X |
| **Compatibility** | `REQUIRES`, `REQUIRES_MUTUAL`, `EXCLUDES`, `COMPATIBLE` |
| **Configuration** | Bundle cardinality; characteristic constraints |

Examples:

- Unlimited 5G plan **REQUIRES** a 5G-capable device.
- Fiber 1 Gbps **REQUIRES** Wi‑Fi 6 router equipment (rent or BYO).
- Legacy 3G plan **EXCLUDES** eSIM-only handsets.
- HBO add-on **COMPATIBLE** with Entertainment TV pack.

---

## How the four business entities fit

### Plans

```
ProductOffering "Unlimited 5G Family 24mo"
  ├─ productSpecification → PlanProductSpecification "Mobile Postpaid Unlimited"
  │     ├─ characteristics: data=Unlimited, network=5G, …
  │     └─ serviceSpecification → Mobile Access CFS → 5G Core RFS
  ├─ bundledProductOffering:
  │     ├─ SIM offering (mandatory)
  │     ├─ Device offering (0..1, optional)
  │     └─ Add-on offerings (0..N)
  ├─ productOfferingPrice: MRC ₹999, OTC activation ₹0
  └─ productOfferingTerm: 24 months
```

### Devices

```
ProductOffering "iPhone 16 128GB Black — EMI 12mo"
  ├─ productSpecification → DeviceProductSpecification
  │     └─ resourceSpecification → PhysicalResourceSpecification (vendor/model/sku)
  ├─ prodSpecCharValueUse: storage=128, color=Black
  └─ prices: OTC / installment schedule
```

### Services

Not usually sold alone; linked under plan/product specs.

```
ServiceSpecification "Broadband Access CFS"
  └─ RFS "GPON Access RFS"
        └─ ResourceSpecification "ONT Equipment", "OLT Port"
```

### Equipment (CPE / network gear)

```
ProductOffering "Wi‑Fi 6 Mesh Router — Rental"
  ├─ productSpecification → EquipmentProductSpecification
  │     └─ PhysicalResourceSpecification (vendor, model, part, sku)
  ├─ priceType recurring (rental) OR oneTime (sale)
  └─ compatibility: REQUIRES Fiber plan ≥ 300 Mbps
```

---

## Bundle patterns

| Pattern | Use when |
| --- | --- |
| **Atomic offering** | Single plan / device / equipment SKU |
| **Fixed bundle** | Always-together items (plan + SIM) |
| **Configurable bundle** | Choose device from list; 0–N add-ons (`bundledProductOfferingOption`) |
| **Nested bundle** | Enterprise multi-site: site bundle inside enterprise solution |
| **Cross-product dependency** | Add-on requires base plan on account (compatibility rule, not parent-child) |

---

## Lifecycle & versioning

Recommended statuses: `InDesign` → `Test` → `Active` → `Retired` → `Obsolete`.

- New promo / price → new **ProductOffering** (or new price version), reuse same ProductSpecification.
- Technical change affecting fulfillment → new **ProductSpecification** version; migrate relationships as needed.
- Never mutate Active offerings in place for commercial changes that affect in-flight orders.

---

## Repository layout

```
Telecom Product Catalog/
├── README.md                 ← this design
├── MODEL.md                  ← entity dictionary & relationships
├── schemas/                  ← JSON Schemas (logical model)
├── examples/                 ← sample catalog JSON
└── ddl/                      ← relational starter schema
```

Aligns with TMF Open API field names so it can expose TMF620/633/634-compatible REST resources with minimal mapping.
