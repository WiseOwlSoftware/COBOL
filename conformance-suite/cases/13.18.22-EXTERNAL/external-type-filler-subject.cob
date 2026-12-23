*>--- conformance-case
*> id: external-type-filler-subject
*> rules: [SR-13.16.3-7, GR-13.18.22.4-3]
*> source-format: free
*> portable: unverified
*>---
*> 13.16.3 SR7: "The data-name format of the entry-name clause shall be specified for any entry containing the GLOBAL or
*> EXTERNAL clause". The type brings the EXTERNAL clause (13.18.57.4 GR1), and the entry has no data-name.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTFLR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T TYPEDEF EXTERNAL PIC X.
01 FILLER TYPE T.
PROCEDURE DIVISION.
    CONTINUE.
    STOP RUN.
