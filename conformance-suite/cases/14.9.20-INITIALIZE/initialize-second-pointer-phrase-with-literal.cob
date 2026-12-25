*>--- conformance-case
*> id: initialize-second-pointer-phrase-with-literal
*> rules: [2002-SR-14.8.19.2-2, 2014-SR-14.9.19.2-2,
*>    SR-14.9.20.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: initialize-second-pointer-phrase-with-literal-ok
*> source-format: free
*>---
*> §2023:14.9.20.3 SR3 (§2014:14.9.19.2 SR2, §2002:14.8.19.2 SR2):
*> "For each DATA-POINTER, [...] or PROGRAM-POINTER phrase
*> specified as the category-name in the REPLACING phrase,
*> identifier-2 shall be specified." The first phrase has one, the
*> second has a literal. The control has an identifier in both.
*> Fails if only the first phrase is checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. INIPP2L.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  X  PIC X.
01  P1 USAGE POINTER.
01  P2 USAGE POINTER.
01  R1 USAGE PROGRAM-POINTER.
01  R2 USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN-P.
    SET P2 TO ADDRESS OF X
    SET R2 TO ADDRESS OF PROGRAM "INIPP2L"
    INITIALIZE P1 R1 REPLACING DATA-POINTER DATA BY P2 PROGRAM-POINTER DATA BY "A" *> <<
    IF P1 = P2 AND P1 NOT = NULL
        DISPLAY "DATA-POINTER"
    END-IF
    IF R1 = R2 AND R1 NOT = NULL
        DISPLAY "PROGRAM-POINTER"
    END-IF
    STOP RUN.
END PROGRAM INIPP2L.
