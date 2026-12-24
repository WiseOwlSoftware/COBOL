*>--- conformance-case
*> id: 2002-SR-12_2_6_2-25-3
*> rules: [2002-SR-12.2.6.2-25, 2014-SR-12.3.6.2-29, SR-12.3.7.3-29]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR25: "Data-name-1 shall be described in the working-storage or local-storage section as either an
*> elementary unsigned integer of 6 digits described implicitly or explicitly as usage display, or an alphanumeric group
*> item consisting of two elementary unsigned integers of 3 digits described implicitly or explicitly as usage display."
*> A refusal: the item of the CURSOR clause is an elementary alphanumeric one of 6 characters. The rule allows an
*> alphanumeric item only as a group of two integers.
*> The later texts have the same rule: §2014:12.3.6.2 SR29, §2023:12.3.7.3 SR29.
IDENTIFICATION DIVISION.
PROGRAM-ID. CURALN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS CUR-POS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CUR-POS PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
