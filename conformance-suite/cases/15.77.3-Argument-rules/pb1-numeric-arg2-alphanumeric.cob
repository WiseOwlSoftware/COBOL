*>--- conformance-case
*> id: pb1-numeric-arg2-alphanumeric
*> rules: [AR-15.77.3-1, RV-15.6-T21.71, 2014-RV-15.6-T22.66,
*>    2014-AR-15.72.2-1]
*> source-format: free
*> portable: unverified
*>---
*> ISO 15.77.3 rule 1 - "Argument-1 and argument-2 shall be of class numeric." The SECOND argument matters
*> on its own: the screen walks every argument position, and a rule naming argument-2 is only enforced if
*> the walk does not stop at the first. FUNCTION REM(6 A) with A alphanumeric was accepted and coerced.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1NUMARG2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(2) VALUE "03".
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION REM(6 A).
    STOP RUN.
