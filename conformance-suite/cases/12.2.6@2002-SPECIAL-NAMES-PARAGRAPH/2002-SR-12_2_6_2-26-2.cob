*>--- conformance-case
*> id: 2002-SR-12_2_6_2-26-2
*> rules: [2002-SR-12.2.6.2-26, 2014-SR-12.3.6.2-30, SR-12.3.7.3-30]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.6.2 SR26: "Data-name-2 shall be described in the working-storage or local-storage section as an
*> alphanumeric data item 4 characters in length." A refusal: the item of the CRT STATUS clause has 3 characters. A
*> compiler that accepts it cannot store the 4 characters of a CRT status.
*> The later texts have the same rule: §2014:12.3.6.2 SR30, §2023:12.3.7.3 SR30.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRT3.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CRT-ST PIC X(3).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
