*>--- conformance-case
*> id: pb1136-invoke-receiver-not-object-reference
*> rules: [SR-14.9.23.3-1, 2014-SR-14.9.22.2-1, 2002-SR-14.8.22.2-1]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1136-invoke-receiver-not-object-reference-control
*>---
      *> ISO §2023:14.9.23.3 SR1: "Identifier-1 shall be an object reference."
      *> X5 is PIC X(5), so the INVOKE is refused under SR1 - the diagnostic
      *> used to print SR3 (the object-class-name rule).  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5 PIC X(5).
       01 U1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           IF U1 NOT = NULL
               INVOKE X5 "GREET"  *> <<
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PB1136N1.
