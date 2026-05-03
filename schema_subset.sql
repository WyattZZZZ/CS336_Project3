-- PRIMARY APPLICATION TABLE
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
    edit_status SMALLINT REFERENCES editstatus(edit_status)
);

-- ADDED FOR TESTS: DENIAL LOGIC
CREATE TABLE applicationdenial (
    ID INTEGER REFERENCES application(ID),
    denial_reason_code SMALLINT,  
    denial_number SMALLINT,      
    PRIMARY KEY (ID, denial_number)
);

CREATE TABLE denialreason1 (denial_reason_1 SMALLINT PRIMARY KEY, denial_reason_name_1 TEXT);
INSERT INTO denialreason1 (denial_reason_1, denial_reason_name_1) VALUES (1, 'Debt-to-income ratio'), (3, 'Credit history');

-- LOOKUP TABLES
CREATE TABLE loantype (loan_type SMALLINT PRIMARY KEY, loan_type_name TEXT);
INSERT INTO loantype (loan_type, loan_type_name) VALUES (1, 'Conventional'), (2, 'FHA-insured');

CREATE TABLE propertytype (property_type SMALLINT PRIMARY KEY, property_type_name TEXT);
INSERT INTO propertytype (property_type, property_type_name) VALUES (1, 'One-to-four family dwelling'), (2, 'Manufactured housing');

CREATE TABLE loanpurpose (loan_purpose SMALLINT PRIMARY KEY, loan_purpose_name TEXT);
INSERT INTO loanpurpose (loan_purpose, loan_purpose_name) VALUES (1, 'Home purchase'), (3, 'Refinancing');

CREATE TABLE owneroccupancy (owner_occupancy SMALLINT PRIMARY KEY, owner_occupancy_name TEXT);
INSERT INTO owneroccupancy (owner_occupancy, owner_occupancy_name) VALUES (1, 'Owner-occupied as a principal dwelling'), (2, 'Not owner-occupied');

CREATE TABLE actiontaken (action_taken SMALLINT PRIMARY KEY, action_taken_name TEXT);
INSERT INTO actiontaken (action_taken, action_taken_name) VALUES (1, 'Loan originated'), (3, 'Application denied');

CREATE TABLE preapproval (preapproval SMALLINT PRIMARY KEY, preapproval_name TEXT);
INSERT INTO preapproval (preapproval, preapproval_name) VALUES (1, 'Preapproval requested'), (2, 'Preapproval not requested');

CREATE TABLE purchasertype (purchaser_type SMALLINT PRIMARY KEY, purchaser_type_name TEXT);
INSERT INTO purchasertype (purchaser_type, purchaser_type_name) VALUES (0, 'Not applicable'), (1, 'Fannie Mae');

CREATE TABLE hoepastatus (hoepa_status SMALLINT PRIMARY KEY, hoepa_status_name TEXT);
INSERT INTO hoepastatus (hoepa_status, hoepa_status_name) VALUES (1, 'HOEPA loan'), (2, 'Not a HOEPA loan');

CREATE TABLE lienstatus (lien_status SMALLINT PRIMARY KEY, lien_status_name TEXT);
INSERT INTO lienstatus (lien_status, lien_status_name) VALUES (1, 'Secured by a first lien'), (2, 'Secured by a junior lien');

-- DEMOGRAPHICS
CREATE TABLE applicantsex (applicant_sex SMALLINT PRIMARY KEY, applicant_sex_name TEXT);
INSERT INTO applicantsex (applicant_sex, applicant_sex_name) VALUES (1, 'Male'), (2, 'Female');

CREATE TABLE applicantethnicity (applicant_ethnicity SMALLINT PRIMARY KEY, applicant_ethnicity_name TEXT);
INSERT INTO applicantethnicity (applicant_ethnicity, applicant_ethnicity_name) VALUES (1, 'Hispanic or Latino'), (2, 'Not Hispanic or Latino');

-- GEOGRAPHY
CREATE TABLE state (state_code SMALLINT PRIMARY KEY, state_name TEXT, state_abbr TEXT);
INSERT INTO state (state_code, state_name, state_abbr) VALUES (34, 'New Jersey', 'NJ'), (36, 'New York', 'NY');

CREATE TABLE county (county_code SMALLINT PRIMARY KEY, county_name TEXT);
INSERT INTO county (county_code, county_name) VALUES (1, 'Atlantic County'), (3, 'Bergen County');

CREATE TABLE location (
    location_id SERIAL PRIMARY KEY,
    state_code SMALLINT REFERENCES state(state_code),
    county_code SMALLINT REFERENCES county(county_code)
);

-- INSTITUTIONS
CREATE TABLE agency (agency_code SMALLINT PRIMARY KEY, agency_name TEXT, agency_abbr TEXT);
INSERT INTO agency (agency_code, agency_name, agency_abbr) VALUES (1, 'Office of the Comptroller of the Currency', 'OCC'), (7, 'National Credit Union Administration', 'NCUA');

CREATE TABLE institution (respondent_id TEXT PRIMARY KEY, agency_code SMALLINT REFERENCES agency(agency_code));