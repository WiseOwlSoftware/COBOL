*>--- conformance-case
*> id: class-condition-on-a-program-pointer
*> rules: [2014-SR-8.8.4.1.3.2-1, SR-8.8.4.4.3-1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: class-condition-on-a-program-pointer-control
*> source-format: free
*>---
*> §2014:8.8.4.1.3.2 SR1: "Identifier-1 shall not reference a data item of
*> class index, object, or pointer or a variable-length group."
*> §2023:8.8.4.4.3 SR1 names the pointer too. A program-pointer is of class
*> pointer, as a data-pointer is.
*> Accepted by a compiler that refuses USAGE POINTER and no other pointer.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BCPP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
01 X PIC X(3) VALUE "012".
PROCEDURE DIVISION.
MAIN-P.
    SET PP TO NULL
    IF PP IS NUMERIC DISPLAY "NUMERIC" END-IF *> <<
    STOP RUN.
