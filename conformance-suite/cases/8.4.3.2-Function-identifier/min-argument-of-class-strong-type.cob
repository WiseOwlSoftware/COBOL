*>--- conformance-case
*> id: min-argument-of-class-strong-type
*> rules: [SR-8.4.3.2.3-8, AR-15.63.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: character_arguments_of_min
*> source-format: free
*>---
*> Argument-1 of MIN is not of class boolean, message-tag, object or
*> pointer, nor a strongly-typed group item; SG is a strongly-typed group
*> item (§2023:15.63.3 AR1, §2023:8.4.3.2.3 SR8). The control has the
*> same program with an argument that the function takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. CHARACTE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE "AB".
01 BO PIC 1(3) VALUE B"101".
01 OB USAGE OBJECT REFERENCE.
01 PT USAGE POINTER.
01 TDEF TYPEDEF STRONG.
   05 TF PIC X(2).
01 SG TYPE TDEF.
01 E PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MIN (SG SG) TO E *> <<
    DISPLAY "MIN " E
    STOP RUN.
