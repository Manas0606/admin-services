-- Oracle 26ai seed data generated from master-authentication_method.csv; 5 rows.
INSERT INTO master.authentication_method (code, method_seq, lang_code, is_active, cr_by, cr_dtimes) VALUES ('PWD', 1, 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
INSERT INTO master.authentication_method (code, method_seq, lang_code, is_active, cr_by, cr_dtimes) VALUES ('OTP', 2, 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
INSERT INTO master.authentication_method (code, method_seq, lang_code, is_active, cr_by, cr_dtimes) VALUES ('FINGERPRINT', 3, 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
INSERT INTO master.authentication_method (code, method_seq, lang_code, is_active, cr_by, cr_dtimes) VALUES ('IRIS', 4, 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
INSERT INTO master.authentication_method (code, method_seq, lang_code, is_active, cr_by, cr_dtimes) VALUES ('FACE', 5, 'eng', TRUE, 'superadmin', LOCALTIMESTAMP);
