      *>--- conformance-case
      *> id: SR-14_9_36_3-2
      *> rules: [SR-14.9.36.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.36.3 SR2 (ROLLBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SFILE.
       01  SREC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SFILE ON ASCENDING KEY SREC
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           ROLLBACK
           DISPLAY "AFTER ROLLBACK"
           STOP RUN.
       IN-PROC.
           MOVE "CCC" TO SREC
           RELEASE SREC
           MOVE "AAA" TO SREC
           RELEASE SREC
           MOVE "BBB" TO SREC
           RELEASE SREC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SFILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SREC
               END-RETURN
           END-PERFORM.
