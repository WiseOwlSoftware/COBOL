      *>--- conformance-case
      *> id: 2002-GR-10_3-p5
      *> rules: [2002-GR-10.3-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.3 p5 (Structured compilation group). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What observable behavior, if any, does the 2002
      *> text attach to a contained source unit's code being
      *> 'inseparable' from its container's, beyond the separate
      *> visibility and CALL rules? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(10) VALUE "UNSET".
       PROCEDURE DIVISION.
           DISPLAY "OUTER START"
           CALL "INNERPROG" USING WS-MSG
           DISPLAY WS-MSG
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-MSG PIC X(10).
       PROCEDURE DIVISION USING LK-MSG.
           DISPLAY "IN INNER"
           MOVE "SET-BY-INR" TO LK-MSG
           EXIT PROGRAM.
       END PROGRAM INNERPROG.
       END PROGRAM OUTERPROG.
