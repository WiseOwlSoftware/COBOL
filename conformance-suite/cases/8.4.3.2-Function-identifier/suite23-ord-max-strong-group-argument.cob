*>--- conformance-case
*> id: suite23-ord-max-strong-group-argument
*> rules: [SR-8.4.3.2.3-8, 2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8,
*>    2014-AR-15.66.2-1, 2002-AR-15.58.2-1]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: suite23_argument_classes_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the
*> number, class, category, and type of argument-1 are given for
*> intrinsic functions in the definition of that intrinsic function in
*> Clause 15, Intrinsic functions".
*> §2023:15.71.3 AR1 is such a rule: argument-1 shall not be "of class
*> boolean, message-tag, object, or pointer, nor shall it be a
*> strongly-typed group item". SG is a group item of a type declared
*> with STRONG.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGCLS23.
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
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MAX(AN AN) TO R
    DISPLAY "MAX     " R
    MOVE FUNCTION ORD-MAX(SG SG) TO E *> <<
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN(AN AN) TO E
    DISPLAY "ORD-MIN " E
    STOP RUN.
