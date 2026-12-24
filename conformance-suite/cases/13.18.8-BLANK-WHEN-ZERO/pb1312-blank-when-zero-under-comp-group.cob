*>--- conformance-case
*> id: pb1312-blank-when-zero-under-comp-group
*> rules: [SR-13.18.8.3-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB1312 - BLANK WHEN ZERO on an item whose group gives it usage COMPUTATIONAL.
*>
*> ISO §2023:13.18.8.3 SR2: "The subject of the entry shall be implicitly or explicitly described as usage
*> display or usage national." PIC 999 describes a numeric item, which usage COMPUTATIONAL admits
*> (§2023:13.18.60.3 SR3), so the clause is the fault and not the PICTURE.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1312B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H USAGE COMPUTATIONAL.
   05 B PIC 999 BLANK WHEN ZERO.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
