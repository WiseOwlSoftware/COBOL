*>--- conformance-case
*> id: pb8432-sync-group-of-index-items-below-2023
*> rules: [SR-13.18.55.3-1, 2014-SR-13.18.55.2-1]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8432 - SYNCHRONIZED on a group item whose USAGE clause takes no PICTURE.
*>
*> COBOL-2023 introduced the clause on a group item (§2023:E.3.2 item 6; §2014:13.18.55.2 SR1 has it on an
*> elementary item alone), and G is a group item whatever usage it gives the items under it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8432M.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE INDEX SYNCHRONIZED.
   05 A.
   05 B.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
