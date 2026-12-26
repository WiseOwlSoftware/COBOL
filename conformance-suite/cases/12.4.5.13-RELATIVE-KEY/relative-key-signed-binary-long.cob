*>--- conformance-case
*> id: relative-key-signed-binary-long
*> rules: [SR-12.4.5.13.3-2, 2014-SR-12.4.4.12.2-2, 2002-SR-12.3.4.13.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: relative-key-signed-binary-long-control
*> requires: [A.3-16]
*> source-format: free
*>---
*> §2023:12.4.5.13.3 SR2: "Data-name-1 shall reference an unsigned integer data item". An item of usage BINARY-LONG
*> without the word UNSIGNED is signed, as SIGNED is an optional word (§2023:13.18.60.2), and it has no PICTURE clause that
*> could show an S.
*> Fails if the sign is looked for in the PICTURE character-string alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12RKS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12RKS.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK. *> <<
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
WORKING-STORAGE SECTION.
01 RK USAGE BINARY-LONG.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
