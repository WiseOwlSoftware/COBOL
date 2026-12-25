*>--- conformance-case
*> id: min-of-strongly-typed-groups
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.63.3-1, 2014-AR-15.59.2-1, 2002-AR-15.51.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: min_argument_classes_control
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> §2002:15.51.2 AR1 is such a rule: "Argument-1 shall not be of class
*> boolean, object, or pointer, nor shall it be a strongly-typed group item."
*> SG is a strongly-typed group item.
IDENTIFICATION DIVISION.
PROGRAM-ID. MINCLS02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 BO PIC 1(3) VALUE B"101".
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 TDEF TYPEDEF STRONG.
  05 TF PIC X(2).
01 SG TYPE TDEF.
01 R PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MIN(SG SG) TO R *> <<
    DISPLAY "MIN " R
    STOP RUN.
