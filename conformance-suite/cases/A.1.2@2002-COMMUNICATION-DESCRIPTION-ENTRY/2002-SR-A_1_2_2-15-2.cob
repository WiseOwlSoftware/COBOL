*>--- conformance-case
*> id: 2002-SR-A_1_2_2-15-2
*> rules: [2002-SR-A.1.2.2-15]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.2 SR15: "Data-name-1, data-name-2, data-name-3, data-name-4, data-name-5, and data-name-6 shall be unique
*> within the CD entry. Within this series, any data-name may be replaced by the reserved word FILLER." A refusal: the
*> entry names DUP-NAME in its SYMBOLIC TERMINAL clause and in its STATUS KEY clause. A compiler that accepts it fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDDUPIO.
DATA DIVISION.
COMMUNICATION SECTION.
CD  IOCD FOR I-O
    SYMBOLIC TERMINAL IS DUP-NAME
    STATUS KEY IS DUP-NAME.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
