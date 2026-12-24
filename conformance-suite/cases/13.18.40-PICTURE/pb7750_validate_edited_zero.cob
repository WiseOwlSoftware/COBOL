*>--- conformance-case
*> id: pb7750_validate_edited_zero
*> rules: [GR-13.18.40.4-15, 2002-GR-13.16.38.3-14, 2014-GR-13.18.40.3-14]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7750, determination D-VALIDATE-EDITED-ZERO. The edit of zero in PIC ZZ.ZZ is all spaces: "If the value is zero and
*> the zero-suppression symbol is the symbol 'Z', all character positions of the item will contain the character space"
*> (§2014:13.18.40.4 rule 7 b)). Format validation (§2002:13.16.38.3 GR14, §2014:13.18.40.3 GR14, §2023:13.18.40.4 GR15) accepts
*> it, because MOVE ZERO stored it. A period between spaces is the edit of no value, and a value other than zero has its period
*> and both digits after it.
*>
*> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN: the edited zero K, "  .  " E, " 1.50" K, " 1 50" E.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7750.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 N PIC ZZ.ZZ.
01 S PIC X VALUE "?"
      VALIDATE-STATUS "E" WHEN ERROR FOR N
      VALIDATE-STATUS "K" WHEN NO ERROR FOR N.
PROCEDURE DIVISION.
MAIN-P.
    MOVE ZERO TO N
    VALIDATE G
    DISPLAY "ZERO " S
    MOVE "  .  " TO G
    VALIDATE G
    DISPLAY "POINT " S
    MOVE " 1.50" TO G
    VALIDATE G
    DISPLAY "VALUE " S
    MOVE " 1 50" TO G
    VALIDATE G
    DISPLAY "NO POINT " S
    STOP RUN.
