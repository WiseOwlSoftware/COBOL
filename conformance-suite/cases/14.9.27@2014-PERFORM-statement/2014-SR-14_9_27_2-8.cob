      *>--- conformance-case
      *> id: 2014-SR-14_9_27_2-8
      *> rules: [2014-SR-14.9.27.2-8]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.2 SR8 (PERFORM statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8FRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS S-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1 VALUE B"0".
       01 I PIC 9 VALUE 0.
       01 J PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       01 C-E PIC 9 VALUE 0.
       01 CX REDEFINES C-E PIC X.
       01 Q USAGE POINTER.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM UNTIL B
               MOVE B"1" TO B
               ADD 1 TO C
           END-PERFORM
           MOVE C TO C-E
           DISPLAY "BOOL " CX
           MOVE 0 TO C
           PERFORM UNTIL B-NOT B
               ADD 1 TO C
               MOVE B"0" TO B
           END-PERFORM
           MOVE C TO C-E
           DISPLAY "BNOT " CX
           MOVE 0 TO C
           SET SW1 TO OFF
           PERFORM UNTIL S-ON
               ADD 1 TO C
               SET SW1 TO ON
           END-PERFORM
           MOVE C TO C-E
           DISPLAY "SWIT " CX
           MOVE 0 TO C
           SET Q TO NULL
           PERFORM UNTIL Q NOT = NULL
               ADD 1 TO C
               SET Q TO ADDRESS OF X
           END-PERFORM
           MOVE C TO C-E
           DISPLAY "PTR " CX
           MOVE 0 TO C
           MOVE B"0" TO B
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
                   AFTER J FROM 1 BY 1 UNTIL B
               ADD 1 TO C
               IF J = 2
                   MOVE B"1" TO B
               END-IF
           END-PERFORM
           MOVE C TO C-E
           DISPLAY "CND2 " CX
           CALL "SR8SUB" AS NESTED USING OMITTED
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9.
       PROCEDURE DIVISION USING OPTIONAL L.
       SUB-P.
           PERFORM UNTIL L IS OMITTED
               DISPLAY "BAD"
           END-PERFORM
           DISPLAY "OMIT"
           EXIT PROGRAM.
       END PROGRAM SR8SUB.
       END PROGRAM SR8FRM.
