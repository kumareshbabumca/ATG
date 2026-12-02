-- Telecom Product Catalog — relational starter schema
-- Aligned with TMF620 / TMF633 / TMF634 concepts (logical model).
-- PostgreSQL dialect; adjust types for Oracle / MySQL as needed.

CREATE TABLE catalog (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    catalog_type        VARCHAR(32) NOT NULL CHECK (catalog_type IN ('product', 'service', 'resource')),
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    version             VARCHAR(32),
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ,
    last_update         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE category (
    id                  VARCHAR(64) PRIMARY KEY,
    catalog_id          VARCHAR(64) REFERENCES catalog(id),
    parent_id           VARCHAR(64) REFERENCES category(id),
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    is_root             BOOLEAN NOT NULL DEFAULT FALSE,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign'
);

CREATE TABLE product_specification (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    brand               VARCHAR(128),
    product_number      VARCHAR(64),
    spec_type           VARCHAR(64) NOT NULL,
    -- PlanProductSpecification | DeviceProductSpecification |
    -- EquipmentProductSpecification | ServiceProductSpecification
    is_bundle           BOOLEAN NOT NULL DEFAULT FALSE,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    version             VARCHAR(32),
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ,
    last_update         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE product_spec_characteristic (
    id                  VARCHAR(64) PRIMARY KEY,
    product_spec_id     VARCHAR(64) NOT NULL REFERENCES product_specification(id),
    name                VARCHAR(128) NOT NULL,
    description         TEXT,
    value_type          VARCHAR(32) NOT NULL,
    configurable        BOOLEAN NOT NULL DEFAULT FALSE,
    min_cardinality     INT DEFAULT 0,
    max_cardinality     INT DEFAULT 1,
    extensible          BOOLEAN DEFAULT FALSE,
    regex               VARCHAR(255),
    UNIQUE (product_spec_id, name)
);

CREATE TABLE product_spec_char_value (
    id                  VARCHAR(64) PRIMARY KEY,
    characteristic_id   VARCHAR(64) NOT NULL REFERENCES product_spec_characteristic(id),
    value               TEXT NOT NULL,
    unit_of_measure     VARCHAR(32),
    is_default          BOOLEAN NOT NULL DEFAULT FALSE,
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ
);

CREATE TABLE product_spec_relationship (
    id                  VARCHAR(64) PRIMARY KEY,
    from_spec_id        VARCHAR(64) NOT NULL REFERENCES product_specification(id),
    to_spec_id          VARCHAR(64) NOT NULL REFERENCES product_specification(id),
    relationship_type   VARCHAR(32) NOT NULL,
    -- migration | substitution | dependency | exclusivity | recommendation
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ
);

CREATE TABLE service_specification (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    spec_type           VARCHAR(64) NOT NULL,
    -- CustomerFacingServiceSpecification | ResourceFacingServiceSpecification
    is_bundle           BOOLEAN NOT NULL DEFAULT FALSE,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    version             VARCHAR(32),
    last_update         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE service_spec_relationship (
    id                  VARCHAR(64) PRIMARY KEY,
    from_service_id     VARCHAR(64) NOT NULL REFERENCES service_specification(id),
    to_service_id       VARCHAR(64) NOT NULL REFERENCES service_specification(id),
    relationship_type   VARCHAR(32) NOT NULL
    -- migration | dependency | exclusivity | realization
);

CREATE TABLE resource_specification (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    spec_type           VARCHAR(64) NOT NULL,
    -- PhysicalResourceSpecification | LogicalResourceSpecification
    category            VARCHAR(64),
    vendor              VARCHAR(128),
    model               VARCHAR(128),
    part_number         VARCHAR(128),
    sku                 VARCHAR(128),
    is_bundle           BOOLEAN NOT NULL DEFAULT FALSE,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    version             VARCHAR(32),
    last_update         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE product_spec_service_spec (
    product_spec_id     VARCHAR(64) NOT NULL REFERENCES product_specification(id),
    service_spec_id     VARCHAR(64) NOT NULL REFERENCES service_specification(id),
    PRIMARY KEY (product_spec_id, service_spec_id)
);

CREATE TABLE product_spec_resource_spec (
    product_spec_id     VARCHAR(64) NOT NULL REFERENCES product_specification(id),
    resource_spec_id    VARCHAR(64) NOT NULL REFERENCES resource_specification(id),
    PRIMARY KEY (product_spec_id, resource_spec_id)
);

CREATE TABLE service_spec_resource_spec (
    service_spec_id     VARCHAR(64) NOT NULL REFERENCES service_specification(id),
    resource_spec_id    VARCHAR(64) NOT NULL REFERENCES resource_specification(id),
    PRIMARY KEY (service_spec_id, resource_spec_id)
);

CREATE TABLE product_offering (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    is_bundle           BOOLEAN NOT NULL DEFAULT FALSE,
    is_sellable         BOOLEAN NOT NULL DEFAULT TRUE,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    version             VARCHAR(32),
    product_spec_id     VARCHAR(64) REFERENCES product_specification(id),
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ,
    last_update         TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE category_product_offering (
    category_id         VARCHAR(64) NOT NULL REFERENCES category(id),
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    sequence_num        INT NOT NULL DEFAULT 0,
    PRIMARY KEY (category_id, offering_id)
);

CREATE TABLE bundled_product_offering (
    parent_offering_id  VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    child_offering_id   VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    lower_limit         INT NOT NULL DEFAULT 0,
    upper_limit         INT NOT NULL DEFAULT 1,
    default_count       INT NOT NULL DEFAULT 0,
    PRIMARY KEY (parent_offering_id, child_offering_id)
);

CREATE TABLE product_offering_price (
    id                  VARCHAR(64) PRIMARY KEY,
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    name                VARCHAR(255),
    description         TEXT,
    price_type          VARCHAR(32) NOT NULL,
    -- oneTime | recurring | usage | discount
    recurring_period_type   VARCHAR(16),
    recurring_period_length INT,
    unit_of_measure     VARCHAR(32),
    percentage          NUMERIC(9, 4),
    amount              NUMERIC(18, 4) NOT NULL,
    currency            CHAR(3) NOT NULL,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ
);

CREATE TABLE product_offering_term (
    id                  VARCHAR(64) PRIMARY KEY,
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    duration_amount     INT,
    duration_units      VARCHAR(16)
);

CREATE TABLE offering_char_value_use (
    id                  VARCHAR(64) PRIMARY KEY,
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    characteristic_name VARCHAR(128) NOT NULL,
    value               TEXT NOT NULL,
    unit_of_measure     VARCHAR(32)
);

CREATE TABLE offering_channel (
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    channel_id          VARCHAR(64) NOT NULL,
    channel_name        VARCHAR(128),
    PRIMARY KEY (offering_id, channel_id)
);

CREATE TABLE offering_market_segment (
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    segment_id          VARCHAR(64) NOT NULL,
    segment_name        VARCHAR(128),
    PRIMARY KEY (offering_id, segment_id)
);

CREATE TABLE compatibility_rule (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    rule_type           VARCHAR(32) NOT NULL,
    -- REQUIRES | REQUIRES_MUTUAL | EXCLUDES | COMPATIBLE
    subject_entity_type VARCHAR(64) NOT NULL,
    subject_id          VARCHAR(64) NOT NULL,
    target_entity_type  VARCHAR(64) NOT NULL,
    target_id           VARCHAR(64) NOT NULL,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ
);

CREATE TABLE eligibility_rule (
    id                  VARCHAR(64) PRIMARY KEY,
    name                VARCHAR(255) NOT NULL,
    description         TEXT,
    offering_id         VARCHAR(64) NOT NULL REFERENCES product_offering(id),
    match_mode          VARCHAR(8) NOT NULL DEFAULT 'ALL' CHECK (match_mode IN ('ALL', 'ANY')),
    criteria_json       JSONB NOT NULL,
    lifecycle_status    VARCHAR(32) NOT NULL DEFAULT 'InDesign',
    valid_from          TIMESTAMPTZ,
    valid_to            TIMESTAMPTZ
);

CREATE INDEX idx_offering_spec ON product_offering(product_spec_id);
CREATE INDEX idx_offering_status ON product_offering(lifecycle_status);
CREATE INDEX idx_spec_type ON product_specification(spec_type);
CREATE INDEX idx_resource_sku ON resource_specification(sku);
CREATE INDEX idx_compat_subject ON compatibility_rule(subject_entity_type, subject_id);
CREATE INDEX idx_elig_offering ON eligibility_rule(offering_id);
