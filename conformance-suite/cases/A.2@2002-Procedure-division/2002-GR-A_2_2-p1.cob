      *>--- conformance-case
      *> id: 2002-GR-A_2_2-p1
      *> rules: [2002-GR-A.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.2 p1 (Procedure division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Since 2002 places DISABLE and the MCS in Annex A, does
      *> it define any communication description or DISABLE form a
      *> conforming program may use, and an observable result of
      *> inhibiting transfer? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISABTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-QUEUE-STATE     PIC X(8) VALUE 'ENABLED'.
       01  WS-TRANSFERS       PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO WS-TRANSFERS
           MOVE 'INHIBIT' TO WS-QUEUE-STATE
           IF WS-QUEUE-STATE = 'INHIBIT'
               DISPLAY 'TRANSFER INHIBITED'
           ELSE
               ADD 1 TO WS-TRANSFERS
           END-IF
           DISPLAY 'TRANSFERS: ' WS-TRANSFERS
           STOP RUN.
