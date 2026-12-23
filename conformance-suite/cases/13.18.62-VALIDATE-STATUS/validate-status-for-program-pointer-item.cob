*>--- conformance-case
*> id: validate-status-for-program-pointer-item
*> rules: [SR-13.18.62.3-6, 2002-SR-13.16.60.2-5, 2014-SR-13.18.62.2-6]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.62.3 SR6 (2002 13.16.60.2 SR5, 2014 13.18.62.2 SR6): "Identifier-2 shall not be of class index, message-tag,
*> object, or pointer"; message-tag is in the 2023 rule alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. VSPROGG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I USAGE PROGRAM-POINTER.
01 X PIC X.
01 M.
   05 M1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR I.
PROCEDURE DIVISION.
    VALIDATE X
    STOP RUN.
