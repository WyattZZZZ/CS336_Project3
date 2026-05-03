SET statement_timeout = 0;

DROP TABLE IF EXISTS loantype CASCADE;
DROP TABLE IF EXISTS loantype CASCADE;
DROP TABLE IF EXISTS propertytype CASCADE;
DROP TABLE IF EXISTS loanpurpose CASCADE;
DROP TABLE IF EXISTS owneroccupancy CASCADE;
DROP TABLE IF EXISTS preapproval CASCADE;
DROP TABLE IF EXISTS actiontaken CASCADE;
DROP TABLE IF EXISTS purchasertype CASCADE;
DROP TABLE IF EXISTS hoepastatus CASCADE;
DROP TABLE IF EXISTS lienstatus CASCADE;
DROP TABLE IF EXISTS editstatus CASCADE;

DROP TABLE IF EXISTS state CASCADE;
DROP TABLE IF EXISTS county CASCADE;
DROP TABLE IF EXISTS msamd CASCADE;

DROP TABLE IF EXISTS applicantethnicity CASCADE;
DROP TABLE IF EXISTS coapplicantethnicity CASCADE;
DROP TABLE IF EXISTS applicantsex CASCADE;
DROP TABLE IF EXISTS coapplicantsex CASCADE;

DROP TABLE IF EXISTS denialreason1 CASCADE;
DROP TABLE IF EXISTS denialreason2 CASCADE;
DROP TABLE IF EXISTS denialreason3 CASCADE;

CREATE TABLE loantype (
    loan_type SMALLINT PRIMARY KEY,
    loan_type_name TEXT
);

INSERT INTO loantype
SELECT DISTINCT
    NULLIF(loan_type, '')::SMALLINT,
    loan_type_name
FROM preliminary
WHERE loan_type IS NOT NULL AND loan_type <> '';

CREATE TABLE propertytype (
    property_type SMALLINT PRIMARY KEY,
    property_type_name TEXT
);

INSERT INTO propertytype
SELECT DISTINCT
    NULLIF(property_type, '')::SMALLINT,
    property_type_name
FROM preliminary
WHERE property_type IS NOT NULL AND property_type <> '';

CREATE TABLE loanpurpose (
    loan_purpose SMALLINT PRIMARY KEY,
    loan_purpose_name TEXT
);

INSERT INTO loanpurpose
SELECT DISTINCT
    NULLIF(loan_purpose, '')::SMALLINT,
    loan_purpose_name
FROM preliminary
WHERE loan_purpose IS NOT NULL AND loan_purpose <> '';

CREATE TABLE owneroccupancy (
    owner_occupancy SMALLINT PRIMARY KEY,
    owner_occupancy_name TEXT
);

INSERT INTO owneroccupancy
SELECT DISTINCT
    NULLIF(owner_occupancy, '')::SMALLINT,
    owner_occupancy_name
FROM preliminary
WHERE owner_occupancy IS NOT NULL AND owner_occupancy <> '';

CREATE TABLE preapproval (
    preapproval SMALLINT PRIMARY KEY,
    preapproval_name TEXT
);

INSERT INTO preapproval
SELECT DISTINCT
    NULLIF(preapproval, '')::SMALLINT,
    preapproval_name
FROM preliminary
WHERE preapproval IS NOT NULL AND preapproval <> '';

CREATE TABLE actiontaken (
    action_taken SMALLINT PRIMARY KEY,
    action_taken_name TEXT
);

INSERT INTO actiontaken
SELECT DISTINCT
    NULLIF(action_taken, '')::SMALLINT,
    action_taken_name
FROM preliminary
WHERE action_taken IS NOT NULL AND action_taken <> '';

CREATE TABLE purchasertype (
    purchaser_type SMALLINT PRIMARY KEY,
    purchaser_type_name TEXT
);

INSERT INTO purchasertype
SELECT DISTINCT
    NULLIF(purchaser_type, '')::SMALLINT,
    purchaser_type_name
FROM preliminary
WHERE purchaser_type IS NOT NULL AND purchaser_type <> '';

CREATE TABLE hoepastatus (
    hoepa_status SMALLINT PRIMARY KEY,
    hoepa_status_name TEXT
);

INSERT INTO hoepastatus
SELECT DISTINCT
    NULLIF(hoepa_status, '')::SMALLINT,
    hoepa_status_name
FROM preliminary
WHERE hoepa_status IS NOT NULL AND hoepa_status <> '';

CREATE TABLE lienstatus (
    lien_status SMALLINT PRIMARY KEY,
    lien_status_name TEXT
);

INSERT INTO lienstatus
SELECT DISTINCT
    NULLIF(lien_status, '')::SMALLINT,
    lien_status_name
FROM preliminary
WHERE lien_status IS NOT NULL AND lien_status <> '';

CREATE TABLE editstatus (
    edit_status SMALLINT PRIMARY KEY,
    edit_status_name TEXT
);

INSERT INTO editstatus
SELECT DISTINCT
    NULLIF(edit_status, '')::SMALLINT,
    edit_status_name
FROM preliminary
WHERE edit_status IS NOT NULL AND edit_status <> '';

CREATE TABLE state (
    state_code SMALLINT PRIMARY KEY,
    state_name TEXT,
    state_abbr TEXT
);

INSERT INTO state
SELECT DISTINCT
    NULLIF(state_code, '')::SMALLINT,
    state_name,
    state_abbr
FROM preliminary
WHERE state_code IS NOT NULL AND state_code <> '';

CREATE TABLE county (
    county_code SMALLINT PRIMARY KEY,
    county_name TEXT
);

INSERT INTO county
SELECT
    NULLIF(county_code, '')::SMALLINT,
    MIN(county_name)
FROM preliminary
WHERE county_code IS NOT NULL AND county_code <> ''
GROUP BY county_code;

CREATE TABLE msamd (
    msamd INTEGER PRIMARY KEY,
    msamd_name TEXT
);

INSERT INTO msamd
SELECT DISTINCT
    NULLIF(msamd, '')::INTEGER,
    msamd_name
FROM preliminary
WHERE msamd IS NOT NULL AND msamd <> '';

CREATE TABLE applicantethnicity (
    applicant_ethnicity SMALLINT PRIMARY KEY,
    applicant_ethnicity_name TEXT
);

INSERT INTO applicantethnicity
SELECT DISTINCT
    NULLIF(applicant_ethnicity, '')::SMALLINT,
    applicant_ethnicity_name
FROM preliminary
WHERE applicant_ethnicity IS NOT NULL AND applicant_ethnicity <> '';

CREATE TABLE coapplicantethnicity (
    co_applicant_ethnicity SMALLINT PRIMARY KEY,
    co_applicant_ethnicity_name TEXT
);

INSERT INTO coapplicantethnicity
SELECT DISTINCT
    NULLIF(co_applicant_ethnicity, '')::SMALLINT,
    co_applicant_ethnicity_name
FROM preliminary
WHERE co_applicant_ethnicity IS NOT NULL AND co_applicant_ethnicity <> '';

CREATE TABLE applicantsex (
    applicant_sex SMALLINT PRIMARY KEY,
    applicant_sex_name TEXT
);

INSERT INTO applicantsex
SELECT DISTINCT
    NULLIF(applicant_sex, '')::SMALLINT,
    applicant_sex_name
FROM preliminary
WHERE applicant_sex IS NOT NULL AND applicant_sex <> '';

CREATE TABLE coapplicantsex (
    co_applicant_sex SMALLINT PRIMARY KEY,
    co_applicant_sex_name TEXT
);

INSERT INTO coapplicantsex
SELECT DISTINCT
    NULLIF(co_applicant_sex, '')::SMALLINT,
    co_applicant_sex_name
FROM preliminary
WHERE co_applicant_sex IS NOT NULL AND co_applicant_sex <> '';

CREATE TABLE denialreason1 (
    denial_reason_1 SMALLINT PRIMARY KEY,
    denial_reason_name_1 TEXT
);

INSERT INTO denialreason1
SELECT DISTINCT
    NULLIF(denial_reason_1, '')::SMALLINT,
    denial_reason_name_1
FROM preliminary
WHERE denial_reason_1 IS NOT NULL AND denial_reason_1 <> '';

CREATE TABLE denialreason2 (
    denial_reason_2 SMALLINT PRIMARY KEY,
    denial_reason_name_2 TEXT
);

INSERT INTO denialreason2
SELECT DISTINCT
    NULLIF(denial_reason_2, '')::SMALLINT,
    denial_reason_name_2
FROM preliminary
WHERE denial_reason_2 IS NOT NULL AND denial_reason_2 <> '';

CREATE TABLE denialreason3 (
    denial_reason_3 SMALLINT PRIMARY KEY,
    denial_reason_name_3 TEXT
);

INSERT INTO denialreason3
SELECT DISTINCT
    NULLIF(denial_reason_3, '')::SMALLINT,
    denial_reason_name_3
FROM preliminary
WHERE denial_reason_3 IS NOT NULL AND denial_reason_3 <> '';


DROP TABLE IF EXISTS agency CASCADE;
DROP TABLE IF EXISTS institution CASCADE;
DROP TABLE IF EXISTS applicantrace1 CASCADE;
DROP TABLE IF EXISTS applicantrace2 CASCADE;
DROP TABLE IF EXISTS applicantrace3 CASCADE;
DROP TABLE IF EXISTS applicantrace4 CASCADE;
DROP TABLE IF EXISTS applicantrace5 CASCADE;
DROP TABLE IF EXISTS coapplicantrace1 CASCADE;
DROP TABLE IF EXISTS coapplicantrace2 CASCADE;
DROP TABLE IF EXISTS coapplicantrace3 CASCADE;
DROP TABLE IF EXISTS coapplicantrace4 CASCADE;
DROP TABLE IF EXISTS coapplicantrace5 CASCADE;

CREATE TABLE agency (
    agency_code SMALLINT PRIMARY KEY,
    agency_name TEXT,
    agency_abbr TEXT
);

INSERT INTO agency
SELECT DISTINCT 
    NULLIF(agency_code, '')::SMALLINT, 
    agency_name, 
    agency_abbr
FROM preliminary
WHERE agency_code IS NOT NULL AND agency_code <> '';

CREATE TABLE institution (
    respondent_id TEXT PRIMARY KEY,
    agency_code SMALLINT REFERENCES agency(agency_code)
);

INSERT INTO institution (respondent_id, agency_code)
SELECT DISTINCT ON (respondent_id) 
    respondent_id, 
    NULLIF(agency_code, '')::SMALLINT
FROM preliminary
WHERE respondent_id <> ''
ORDER BY respondent_id, agency_code;

CREATE TABLE applicantrace1 (
    applicant_race_1 SMALLINT PRIMARY KEY,
    applicant_race_name_1 TEXT
);
INSERT INTO applicantrace1
SELECT DISTINCT NULLIF(applicant_race_1, '')::SMALLINT, applicant_race_name_1
FROM preliminary WHERE applicant_race_1 <> '';

CREATE TABLE applicantrace2 (
    applicant_race_2 SMALLINT PRIMARY KEY,
    applicant_race_name_2 TEXT
);
INSERT INTO applicantrace2
SELECT DISTINCT NULLIF(applicant_race_2, '')::SMALLINT, applicant_race_name_2
FROM preliminary WHERE applicant_race_2 <> '';

CREATE TABLE applicantrace3 (
    applicant_race_3 SMALLINT PRIMARY KEY,
    applicant_race_name_3 TEXT
);
INSERT INTO applicantrace3
SELECT DISTINCT NULLIF(applicant_race_3, '')::SMALLINT, applicant_race_name_3
FROM preliminary WHERE applicant_race_3 <> '';

CREATE TABLE applicantrace4 (
    applicant_race_4 SMALLINT PRIMARY KEY,
    applicant_race_name_4 TEXT
);
INSERT INTO applicantrace4
SELECT DISTINCT NULLIF(applicant_race_4, '')::SMALLINT, applicant_race_name_4
FROM preliminary WHERE applicant_race_4 <> '';

CREATE TABLE applicantrace5 (
    applicant_race_5 SMALLINT PRIMARY KEY,
    applicant_race_name_5 TEXT
);
INSERT INTO applicantrace5
SELECT DISTINCT NULLIF(applicant_race_5, '')::SMALLINT, applicant_race_name_5
FROM preliminary WHERE applicant_race_5 <> '';
 
CREATE TABLE coapplicantrace1 (
    co_applicant_race_1 SMALLINT PRIMARY KEY,
    co_applicant_race_name_1 TEXT
);
INSERT INTO coapplicantrace1
SELECT DISTINCT NULLIF(co_applicant_race_1, '')::SMALLINT, co_applicant_race_name_1
FROM preliminary WHERE co_applicant_race_1 <> '';

CREATE TABLE coapplicantrace2 (
    co_applicant_race_2 SMALLINT PRIMARY KEY,
    co_applicant_race_name_2 TEXT
);
INSERT INTO coapplicantrace2
SELECT DISTINCT NULLIF(co_applicant_race_2, '')::SMALLINT, co_applicant_race_name_2
FROM preliminary WHERE co_applicant_race_2 <> '';

CREATE TABLE coapplicantrace3 (
    co_applicant_race_3 SMALLINT PRIMARY KEY,
    co_applicant_race_name_3 TEXT
);
INSERT INTO coapplicantrace3
SELECT DISTINCT NULLIF(co_applicant_race_3, '')::SMALLINT, co_applicant_race_name_3
FROM preliminary WHERE co_applicant_race_3 <> '';

CREATE TABLE coapplicantrace4 (
    co_applicant_race_4 SMALLINT PRIMARY KEY,
    co_applicant_race_name_4 TEXT
);
INSERT INTO coapplicantrace4
SELECT DISTINCT NULLIF(co_applicant_race_4, '')::SMALLINT, co_applicant_race_name_4
FROM preliminary WHERE co_applicant_race_4 <> '';

CREATE TABLE coapplicantrace5 (
    co_applicant_race_5 SMALLINT PRIMARY KEY,
    co_applicant_race_name_5 TEXT
);
INSERT INTO coapplicantrace5
SELECT DISTINCT NULLIF(co_applicant_race_5, '')::SMALLINT, co_applicant_race_name_5
FROM preliminary WHERE co_applicant_race_5 <> '';

DROP TABLE IF EXISTS applicationrace CASCADE;
DROP TABLE IF EXISTS applicationdenial CASCADE;
DROP TABLE IF EXISTS application CASCADE;
DROP TABLE IF EXISTS location CASCADE;

CREATE TABLE location (
    location_id SERIAL PRIMARY KEY,
    state_code SMALLINT REFERENCES state(state_code),
    county_code SMALLINT REFERENCES county(county_code),
    msamd INTEGER REFERENCES msamd(msamd),
    census_tract_number TEXT,
    population INTEGER,
    minority_population NUMERIC,
    hud_median_family_income INTEGER,
    tract_to_msamd_income NUMERIC,
    number_of_owner_occupied_units INTEGER,
    number_of_1_to_4_family_units INTEGER,
 
    UNIQUE (state_code, county_code, msamd, census_tract_number, population, 
            minority_population, hud_median_family_income, tract_to_msamd_income, 
            number_of_owner_occupied_units, number_of_1_to_4_family_units)
);

INSERT INTO location (
    state_code, 
    county_code, 
    msamd, 
    census_tract_number, 
    population, 
    minority_population, 
    hud_median_family_income, 
    tract_to_msamd_income, 
    number_of_owner_occupied_units, 
    number_of_1_to_4_family_units
)
SELECT DISTINCT
    NULLIF(state_code, '')::SMALLINT,
    NULLIF(county_code, '')::SMALLINT,
    NULLIF(msamd, '')::INTEGER,
    census_tract_number,
    NULLIF(population, '')::INTEGER,
    NULLIF(minority_population, '')::NUMERIC,
    NULLIF(hud_median_family_income, '')::INTEGER,
    NULLIF(tract_to_msamd_income, '')::NUMERIC,
    NULLIF(number_of_owner_occupied_units, '')::INTEGER,
    NULLIF(number_of_1_to_4_family_units, '')::INTEGER
FROM preliminary
WHERE state_code <> ''; 

CREATE TABLE application (
    ID INTEGER PRIMARY KEY,
    respondent_id TEXT REFERENCES institution(respondent_id),
    location_id INTEGER REFERENCES location(location_id),
    as_of_year SMALLINT,
    loan_type SMALLINT REFERENCES loantype(loan_type),
    property_type SMALLINT REFERENCES propertytype(property_type),
    loan_purpose SMALLINT REFERENCES loanpurpose(loan_purpose),
    owner_occupancy SMALLINT REFERENCES owneroccupancy(owner_occupancy),
    loan_amount_000s INT,
    preapproval SMALLINT REFERENCES preapproval(preapproval),
    action_taken SMALLINT REFERENCES actiontaken(action_taken),
    purchaser_type SMALLINT REFERENCES purchasertype(purchaser_type),
    applicant_ethnicity SMALLINT REFERENCES applicantethnicity(applicant_ethnicity),
    co_applicant_ethnicity SMALLINT REFERENCES coapplicantethnicity(co_applicant_ethnicity),
    applicant_sex SMALLINT REFERENCES applicantsex(applicant_sex),
    co_applicant_sex SMALLINT REFERENCES coapplicantsex(co_applicant_sex),
    applicant_income_000s INT,
    rate_spread FLOAT,
    hoepa_status SMALLINT REFERENCES hoepastatus(hoepa_status),
    lien_status SMALLINT REFERENCES lienstatus(lien_status),
    edit_status SMALLINT REFERENCES editstatus(edit_status),
    sequence_number INT,
    application_date_indicator SMALLINT
);

INSERT INTO application (
    ID, respondent_id, location_id, as_of_year, loan_type, 
    property_type, loan_purpose, owner_occupancy, loan_amount_000s, 
    preapproval, action_taken, purchaser_type, applicant_ethnicity, 
    co_applicant_ethnicity, applicant_sex, co_applicant_sex, 
    applicant_income_000s, rate_spread, hoepa_status, lien_status, 
    edit_status, sequence_number, application_date_indicator
)
SELECT 
    P.id::INTEGER,
    P.respondent_id,
    L.location_id,
    NULLIF(P.as_of_year, '')::SMALLINT,
    NULLIF(P.loan_type, '')::SMALLINT,
    NULLIF(P.property_type, '')::SMALLINT,
    NULLIF(P.loan_purpose, '')::SMALLINT,
    NULLIF(P.owner_occupancy, '')::SMALLINT,
    NULLIF(P.loan_amount_000s, '')::INTEGER,
    NULLIF(P.preapproval, '')::SMALLINT,
    NULLIF(P.action_taken, '')::SMALLINT,
    NULLIF(P.purchaser_type, '')::SMALLINT,
    NULLIF(P.applicant_ethnicity, '')::SMALLINT,
    NULLIF(P.co_applicant_ethnicity, '')::SMALLINT,
    NULLIF(P.applicant_sex, '')::SMALLINT,
    NULLIF(P.co_applicant_sex, '')::SMALLINT,
    NULLIF(P.applicant_income_000s, '')::INTEGER,
    NULLIF(P.rate_spread, '')::FLOAT,
    NULLIF(P.hoepa_status, '')::SMALLINT,
    NULLIF(P.lien_status, '')::SMALLINT,
    NULLIF(P.edit_status, '')::SMALLINT,
    NULLIF(P.sequence_number, '')::INTEGER,
    NULLIF(P.application_date_indicator, '')::SMALLINT
FROM preliminary P
JOIN location L ON 
    concat(P.county_code, '|', P.msamd, '|', P.state_code, '|', P.census_tract_number, '|', P.population, '|', P.minority_population, '|', P.hud_median_family_income, '|', P.tract_to_msamd_income, '|', P.number_of_owner_occupied_units, '|', P.number_of_1_to_4_family_units) = 
    concat(L.county_code, '|', L.msamd, '|', L.state_code, '|', L.census_tract_number, '|', L.population, '|', L.minority_population, '|', L.hud_median_family_income, '|', L.tract_to_msamd_income, '|', L.number_of_owner_occupied_units, '|', L.number_of_1_to_4_family_units)
JOIN institution I 
    ON P.respondent_id = I.respondent_id;

CREATE TABLE applicationrace (
    ID INTEGER REFERENCES application(ID),
    race_code SMALLINT,  
    race_number SMALLINT, 
    is_co_applicant BOOLEAN,  
    PRIMARY KEY (ID, race_number, is_co_applicant)
);

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(applicant_race_1, '')::SMALLINT, 1, FALSE FROM preliminary WHERE applicant_race_1 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(applicant_race_2, '')::SMALLINT, 2, FALSE FROM preliminary WHERE applicant_race_2 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(applicant_race_3, '')::SMALLINT, 3, FALSE FROM preliminary WHERE applicant_race_3 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(applicant_race_4, '')::SMALLINT, 4, FALSE FROM preliminary WHERE applicant_race_4 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(applicant_race_5, '')::SMALLINT, 5, FALSE FROM preliminary WHERE applicant_race_5 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(co_applicant_race_1, '')::SMALLINT, 1, TRUE FROM preliminary WHERE co_applicant_race_1 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(co_applicant_race_2, '')::SMALLINT, 2, TRUE FROM preliminary WHERE co_applicant_race_2 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(co_applicant_race_3, '')::SMALLINT, 3, TRUE FROM preliminary WHERE co_applicant_race_3 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(co_applicant_race_4, '')::SMALLINT, 4, TRUE FROM preliminary WHERE co_applicant_race_4 <> '';

INSERT INTO applicationrace (ID, race_code, race_number, is_co_applicant)
SELECT ID, NULLIF(co_applicant_race_5, '')::SMALLINT, 5, TRUE FROM preliminary WHERE co_applicant_race_5 <> '';

DROP TABLE IF EXISTS applicationdenial CASCADE;

CREATE TABLE applicationdenial (
    ID INTEGER REFERENCES application(ID),
    denial_reason_code SMALLINT,  
    denial_number SMALLINT,      
    PRIMARY KEY (ID, denial_number)
);

INSERT INTO applicationdenial (ID, denial_reason_code, denial_number)
SELECT ID, NULLIF(denial_reason_1, '')::SMALLINT, 1 
FROM preliminary 
WHERE denial_reason_1 IS NOT NULL AND denial_reason_1 <> '';

INSERT INTO applicationdenial (ID, denial_reason_code, denial_number)
SELECT ID, NULLIF(denial_reason_2, '')::SMALLINT, 2 
FROM preliminary 
WHERE denial_reason_2 IS NOT NULL AND denial_reason_2 <> '';

INSERT INTO applicationdenial (ID, denial_reason_code, denial_number)
SELECT ID, NULLIF(denial_reason_3, '')::SMALLINT, 3 
FROM preliminary 
WHERE denial_reason_3 IS NOT NULL AND denial_reason_3 <> '';