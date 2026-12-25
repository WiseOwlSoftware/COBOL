*>--- conformance-case
*> id: one_class_of_the_arguments_of_trim_and_substitute
*> rules: [SR-8.4.3.2.3-8, AR-15.96.3-2, AR-15.87.3-1, AR-15.87.3-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of trim-national-character-of-alphanumeric-item and the
*> other tests that name it: each function has an argument of the number,
*> class, category and type that its definition asks for (§2023:8.4.3.2.3
*> SR8). The flagged tests replace the argument in one statement each.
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
    MOVE FUNCTION TRIM (X3 XS) TO E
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
