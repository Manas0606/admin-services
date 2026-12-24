-- Oracle 26ai seed data generated from master-biometric_type.csv; 3 rows.
INSERT INTO master.biometric_type (code, name, descr, lang_code, is_active, cr_by, cr_dtimes) VALUES ('FNR', 'Fingerprint', 'Finger prints of the applicant', 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
INSERT INTO master.biometric_type (code, name, descr, lang_code, is_active, cr_by, cr_dtimes) VALUES ('IRS', 'Iris', 'Iris of the applicant', 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
INSERT INTO master.biometric_type (code, name, descr, lang_code, is_active, cr_by, cr_dtimes) VALUES ('PHT', 'Photo', 'Photo of the face of the applicant', 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
