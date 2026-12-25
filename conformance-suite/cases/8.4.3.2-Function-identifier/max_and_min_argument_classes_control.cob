*>--- conformance-case
*> id: max_and_min_argument_classes_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.59.3-1, AR-15.63.3-1, 2014-AR-15.55.2-1, 2014-AR-15.59.2-1,
*>    2002-AR-15.47.2-1, 2002-AR-15.51.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> The control of the tests that put an object reference, a pointer or a
*> strongly-typed group in the place of AN, an alphanumeric item, in MAX or in
*> MIN. LENGTH takes an argument of any class, so that nothing else refuses the
*> value in those tests.
*> Fails if an alphanumeric argument is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. MAXMINCL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 TDEF TYPEDEF STRONG.
   05 TF PIC X(2).
01 SG TYPE TDEF.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(FUNCTION MAX(AN AN)) TO E
    DISPLAY "MAX " E
    MOVE FUNCTION LENGTH(FUNCTION MIN(AN AN)) TO E
    DISPLAY "MIN " E
    STOP RUN.
