*>--- conformance-case
*> id: pb9186-constant-as-set-size-over-limit
*> rules: [SR-14.9.39.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.39.3 SR34: integer-2 "shall be equal to or less than the maximum size of data-name-3", which LIMIT makes 8. K
*> stands for the literal 99, "as if literal-1 ... were written where constant-name-1 is written" (§2023:13.10.4 GR1).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9186L.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 99.
01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION.
MAIN-P.
    SET SIZE OF D TO K
    STOP RUN.
