# Entity Dictionary

Logical model for a telecom product catalog supporting **Plans**, **Devices**, **Services**, and **Equipment**.

## Relationship diagram

```mermaid
erDiagram
  CATALOG ||--o{ CATEGORY : contains
  CATEGORY ||--o{ CATEGORY : parentOf
  CATEGORY ||--o{ PRODUCT_OFFERING : groups
  CATEGORY ||--o{ SERVICE_CANDIDATE : groups
  CATEGORY ||--o{ RESOURCE_CANDIDATE : groups

  PRODUCT_OFFERING }o--|| PRODUCT_SPECIFICATION : realizes
  PRODUCT_OFFERING ||--o{ PRODUCT_OFFERING_PRICE : pricedBy
  PRODUCT_OFFERING ||--o{ PRODUCT_OFFERING_TERM : terms
  PRODUCT_OFFERING ||--o{ BUNDLED_PRODUCT_OFFERING : bundles
  PRODUCT_OFFERING ||--o{ CHAR_VALUE_USE : restricts
  PRODUCT_OFFERING ||--o{ OFFERING_CHANNEL : soldVia
  PRODUCT_OFFERING ||--o{ OFFERING_MARKET_SEGMENT : targets

  PRODUCT_SPECIFICATION ||--o{ PRODUCT_SPEC_CHARACTERISTIC : defines
  PRODUCT_SPEC_CHARACTERISTIC ||--o{ PRODUCT_SPEC_CHAR_VALUE : allows
  PRODUCT_SPECIFICATION ||--o{ PRODUCT_SPEC_RELATIONSHIP : relates
  PRODUCT_SPECIFICATION }o--o{ SERVICE_SPECIFICATION : fulfilledBy
  PRODUCT_SPECIFICATION }o--o{ RESOURCE_SPECIFICATION : uses

  SERVICE_CANDIDATE }o--|| SERVICE_SPECIFICATION : publishes
  SERVICE_SPECIFICATION ||--o{ SERVICE_SPECIFICATION : cfsToRfs
  SERVICE_SPECIFICATION }o--o{ RESOURCE_SPECIFICATION : requires

  RESOURCE_CANDIDATE }o--|| RESOURCE_SPECIFICATION : publishes
  RESOURCE_SPECIFICATION ||--o{ RESOURCE_SPEC_CHARACTERISTIC : defines

  COMPATIBILITY_RULE }o--o{ PRODUCT_OFFERING : constrains
  COMPATIBILITY_RULE }o--o{ PRODUCT_SPECIFICATION : constrains
  ELIGIBILITY_RULE }o--o{ PRODUCT_OFFERING : qualifies
```

## Entity definitions

### Catalog

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | Unique |
| name | string | e.g. Consumer Mobile Catalog |
| description | string | |
| catalogType | enum | `product` \| `service` \| `resource` |
| lifecycleStatus | enum | InDesign, Active, Retired |
| validFor | TimePeriod | |
| version | string | |
| category | CategoryRef[] | Root categories |

### Category

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | Mobile Plans, Handsets, CPE, … |
| parent | CategoryRef | Optional |
| isRoot | boolean | |
| productOffering | OfferingRef[] | |
| lifecycleStatus | enum | |

### ProductSpecification

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | |
| brand | string | |
| productNumber | string | Internal SKU/family code |
| @type | string | `PlanProductSpecification`, `DeviceProductSpecification`, `EquipmentProductSpecification`, `ServiceProductSpecification` |
| isBundle | boolean | |
| lifecycleStatus | enum | |
| validFor | TimePeriod | |
| version | string | |
| productSpecCharacteristic | Characteristic[] | |
| productSpecificationRelationship | Relationship[] | |
| serviceSpecification | ServiceSpecRef[] | |
| resourceSpecification | ResourceSpecRef[] | |
| attachment | Attachment[] | Spec sheets, images |

#### Telecom subtypes (recommended `@type`)

| @type | Extra / typical fields via characteristics |
| --- | --- |
| PlanProductSpecification | planFamily, billingType (prepaid/postpaid), commitmentOptional |
| DeviceProductSpecification | deviceClass (handset/tablet/wearable), byodSupported |
| EquipmentProductSpecification | equipmentClass (ONT/router/STB/modem), ownershipModel (sale/rent/loaner) |
| ServiceProductSpecification | Thin commercial wrapper when a CFS is sold as a product |

### ProductSpecCharacteristic / Value

| Attribute | Type | Notes |
| --- | --- | --- |
| name | string | e.g. `storageGB` |
| valueType | string | string, number, boolean, … |
| configurable | boolean | Customer-selectable at order |
| minCardinality / maxCardinality | int | |
| productSpecCharacteristicValue | Value[] | Allowed values |
| Value.value / unitOfMeasure | | e.g. `128`, `GB` |
| Value.isDefault | boolean | |

### ProductSpecificationRelationship

| Attribute | Type | Notes |
| --- | --- | --- |
| relationshipType | enum | `migration`, `substitution`, `dependency`, `exclusivity`, `recommendation` |
| productSpecification | Ref | Target |
| validFor | TimePeriod | |

### ProductOffering

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | Customer-facing offer name |
| description | string | |
| isBundle | boolean | |
| isSellable | boolean | false = only inside bundles |
| lifecycleStatus | enum | |
| validFor | TimePeriod | |
| version | string | |
| productSpecification | Ref | Required for atomic offers |
| bundledProductOffering | BundledOffering[] | |
| productOfferingPrice | Price[] | |
| productOfferingTerm | Term[] | |
| prodSpecCharValueUse | CharValueUse[] | Offer-level value subset |
| category | CategoryRef[] | |
| channel | ChannelRef[] | |
| marketSegment | SegmentRef[] | |
| place | PlaceRef[] | Serviceability / sales geography |
| attachment | Attachment[] | Marketing media |

### BundledProductOffering

| Attribute | Type | Notes |
| --- | --- | --- |
| id / name | | Child offering ref |
| bundledProductOfferingOption.numberRelOfferLowerLimit | int | Min selections |
| bundledProductOfferingOption.numberRelOfferUpperLimit | int | Max selections |
| bundledProductOfferingOption.numberRelOfferDefault | int | Default |
| lifecycleStatus | | |

### ProductOfferingPrice

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | |
| priceType | enum | `oneTime`, `recurring`, `usage`, `discount` |
| recurringChargePeriodType | string | month, year |
| recurringChargePeriodLength | int | e.g. 1 |
| price.value / price.unit | Money | |
| unitOfMeasure | string | For usage pricing |
| percentage | number | For discount alterations |
| validFor | TimePeriod | |
| priceAlteration | Alteration[] | |

### ProductOfferingTerm

| Attribute | Type | Notes |
| --- | --- | --- |
| name | string | e.g. 24-month contract |
| duration.amount / units | | 24 / month |
| description | string | Early termination fees, notice |

### ServiceSpecification

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | |
| @type | enum | `CustomerFacingServiceSpecification`, `ResourceFacingServiceSpecification` |
| isBundle | boolean | |
| lifecycleStatus | enum | |
| version | string | |
| specCharacteristic | Characteristic[] | |
| featureSpecification | Feature[] | |
| resourceSpecification | ResourceSpecRef[] | Required for RFS |
| serviceSpecRelationship | Relationship[] | CFS→RFS, dependsOn |
| serviceLevelSpecification | SLARef[] | |

### ResourceSpecification

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | |
| @type | enum | `PhysicalResourceSpecification`, `LogicalResourceSpecification` |
| category | string | Handset, CPE, SIM, Number, … |
| vendor / model / part / sku | string | Physical only |
| isBundle | boolean | |
| lifecycleStatus | enum | |
| resourceSpecCharacteristic | Characteristic[] | |
| featureSpecification | Feature[] | |

### CompatibilityRule

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | |
| ruleType | enum | `REQUIRES`, `REQUIRES_MUTUAL`, `EXCLUDES`, `COMPATIBLE` |
| subjectEntityType | enum | offering \| specification \| productLine |
| subjectId | string | |
| targetEntityType | enum | |
| targetId | string | |
| validFor | TimePeriod | |
| lifecycleStatus | enum | |

### EligibilityRule

| Attribute | Type | Notes |
| --- | --- | --- |
| id | string | |
| name | string | |
| offeringId | string | Subject offering |
| criteria | JSON / Policy | segment, region, channel, credit, existing products |
| matchMode | enum | ALL \| ANY |
| validFor | TimePeriod | |
| lifecycleStatus | enum | |

---

## Mapping cheat sheet

| You want to model… | Create… |
| --- | --- |
| Unlimited 5G postpaid plan | Plan ProductSpec + sellable ProductOffering + MRC price + term |
| iPhone 16 family | Device ProductSpec (chars: storage, color) + Physical ResourceSpec + one Offering per sellable SKU (or one Offering with char value uses) |
| Mesh router rental | Equipment ProductSpec + Physical ResourceSpec + Offering with recurring rental price |
| Voice + Data + SMS capabilities | CFS ServiceSpecs linked from Plan ProductSpec; RFS + resources underneath |
| Plan + phone bundle | Configurable ProductOffering (`isBundle=true`) with plan mandatory, device 0..1 |
| “Only with Fiber plan” | CompatibilityRule `REQUIRES` equipment → fiber plan offering/spec |
| Promo for students | New ProductOffering (same Plan ProductSpec) + EligibilityRule segment=Student + discount price |

---

## Anti-patterns to avoid

1. Putting MRC/OTC on ProductSpecification.
2. Creating a new ProductSpecification for every promo or channel.
3. Modeling devices only as SKU strings with no ResourceSpecification (blocks inventory / fulfillment).
4. Encoding eligibility in UI only — use EligibilityRule / TMF679.
5. Deep inheritance of specs — prefer characteristics and relationships.
6. Collapsing CFS and RFS into one service type — breaks orchestration.
