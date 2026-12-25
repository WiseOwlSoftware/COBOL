*>--- conformance-case
*> id: trim-national-character-of-alphanumeric-item
*> rules: [SR-8.4.3.2.3-8, AR-15.96.3-2]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: one_class_of_the_arguments_of_trim_and_substitute
*> source-format: free
*>---
*> Argument-2 of TRIM is of the class of argument-1, alphanumeric for
*> alphabetic and alphanumeric items; X3 is alphanumeric and CS national
*> (§2023:15.96.3 AR2, §2023:8.4.3.2.3 SR8). The control has the same
*> program with an argument that the function takes.
IDENTIFICATION DIVISION.
PROGRAM-ID. ONECLASS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "AB*".
01 C3 PIC N(3) VALUE N"AB*".
01 N3 PIC 9(3) VALUE 123.
01 XS PIC X VALUE "*".
01 CS PIC N VALUE N"*".
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION TRIM (X3 CS) TO E *> <<
    DISPLAY "TRIM X  " E
    MOVE FUNCTION DISPLAY-OF (FUNCTION TRIM (C3 CS)) TO E
    DISPLAY "TRIM N  " E
    MOVE FUNCTION SUBSTITUTE (X3 XS "2") TO E
    DISPLAY "NUMERIC " E
    MOVE FUNCTION SUBSTITUTE (X3 XS "C") TO E
    DISPLAY "X 2     " E
    MOVE FUNCTION SUBSTITUTE (X3 "A" XS) TO E
    DISPLAY "X 3     " E
    MOVE FUNCTION DISPLAY-OF (FUNCTION SUBSTITUTE (C3 CS N"C")) TO E
    DISPLAY "N 2     " E
    MOVE FUNCTION DISPLAY-OF (FUNCTION SUBSTITUTE (C3 N"A" CS)) TO E
    DISPLAY "N 3     " E
    STOP RUN.
