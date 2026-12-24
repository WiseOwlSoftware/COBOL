*>--- conformance-case
*> id: 2002-SR-A_1_2_2-6-2
*> rules: [2002-SR-A.1.2.2-6]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.2 SR6: "Data-name-1, data-name-2, data-name-3, data-name-4, data-name-5, data-name-6, data-name-7,
*> data-name-8, data-name-9, data-name-10, and data-name-11 shall be unique within the CD entry. Within this series any
*> data-name may be replaced by the reserved word FILLER." A refusal: the entry names DUP-NAME in its SYMBOLIC QUEUE
*> clause and in its STATUS KEY clause. A compiler that accepts it fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDDUPIN.
DATA DIVISION.
COMMUNICATION SECTION.
CD  ICD FOR INPUT
    SYMBOLIC QUEUE IS DUP-NAME
    STATUS KEY IS DUP-NAME.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
