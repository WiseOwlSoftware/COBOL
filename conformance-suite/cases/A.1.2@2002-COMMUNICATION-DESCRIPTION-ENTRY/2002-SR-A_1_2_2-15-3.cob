*>--- conformance-case
*> id: 2002-SR-A_1_2_2-15-3
*> rules: [2002-SR-A.1.2.2-15]
*> source-format: free
*> portable: unverified
*>---
*> §2002:A.1.2.2 SR15: "Data-name-1, data-name-2, data-name-3, data-name-4, data-name-5, and data-name-6 shall be unique
*> within the CD entry. Within this series, any data-name may be replaced by the reserved word FILLER." A refusal: the
*> entry has the series of data-names in place of the clauses, and the first and the sixth are the same. A compiler that
*> accepts it fails.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDPOSDUP.
DATA DIVISION.
COMMUNICATION SECTION.
CD  IOCD FOR I-O
    A1 A2 A3 A4 A5 A1.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
