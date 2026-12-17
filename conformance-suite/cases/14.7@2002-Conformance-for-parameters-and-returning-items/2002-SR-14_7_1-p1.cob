      *>--- conformance-case
      *> id: 2002-SR-14_7_1-p1
      *> rules: [2002-SR-14.7.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.1 p1 (Conformance for parameters and returning
      *> items). An output test: the program must translate and run at
      *> 2002 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           CALL "SUBP" USING A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(3).
       01 Y PIC X(3).
       PROCEDURE DIVISION USING X OPTIONAL Y.
           DISPLAY X
           IF Y IS OMITTED
               DISPLAY "OMITTED"
           ELSE
               DISPLAY "PRESENT"
           END-IF
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
