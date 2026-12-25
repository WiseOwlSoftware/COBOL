*>--- conformance-case
*> id: suite23_argument_classes_control
*> rules: [SR-8.4.3.2.3-8, AR-15.59.3-1, AR-15.71.3-1, AR-15.72.3-1,
*>    2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, 2014-AR-15.55.2-1,
*>    2002-AR-15.47.2-1, 2014-AR-15.66.2-1, 2002-AR-15.58.2-1,
*>    2014-AR-15.67.2-1, 2002-AR-15.59.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the
*> number, class, category, and type of argument-1 are given for
*> intrinsic functions in the definition of that intrinsic function in
*> Clause 15, Intrinsic functions".
*> The control of the tests suite23-max-..., suite23-ord-max-... and
*> suite23-ord-min-...: each puts an item of a class or a type that the
*> function does not take in the place of AN, an alphanumeric item.
*> Both arguments are equal, so the greatest and the least are the
*> first.
*> Fails if an alphanumeric argument is refused, or if the last of two
*> equal arguments gives the number.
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
    MOVE FUNCTION ORD-MAX(AN AN) TO E
    DISPLAY "ORD-MAX " E
    MOVE FUNCTION ORD-MIN(AN AN) TO E
    DISPLAY "ORD-MIN " E
    STOP RUN.
