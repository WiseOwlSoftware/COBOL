*>--- conformance-case
*> id: suite23-max-strong-group-argument
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.59.3-1, 2014-AR-15.55.2-1, 2002-AR-15.47.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: max_and_min_argument_classes_control
*> source-format: free
*>---
*> §2002:8.4.2.2.2 SR6, §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax
*> rule: "Specific rules governing the number, class, category, and type of
*> argument-1 are given for intrinsic functions in the definition of that
*> intrinsic function".
*> §2002:15.47.2 AR1, §2014:15.55.2 AR1 and §2023:15.59.3 AR1 are such a
*> rule: argument-1 shall not be of class boolean, object or pointer, nor a
*> strongly-typed group item. SG is a strongly-typed group item.
*> LENGTH takes an argument of any class: no other rule refuses the value.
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
    MOVE FUNCTION LENGTH(FUNCTION MAX(SG SG)) TO E *> <<
    DISPLAY "MAX " E
    MOVE FUNCTION LENGTH(FUNCTION MIN(AN AN)) TO E
    DISPLAY "MIN " E
    STOP RUN.
