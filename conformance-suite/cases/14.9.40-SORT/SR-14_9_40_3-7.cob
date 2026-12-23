      *>--- conformance-case
      *> id: SR-14_9_40_3-7
      *> rules: [SR-14.9.40.3-7, 2014-SR-14.9.36.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR7 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTHRU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORTFILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORTFILE.
       01  SR.
           05 SR-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORTFILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-1 THROUGH IN-2
               OUTPUT PROCEDURE IS OUT-1 THRU OUT-2
           STOP RUN.
       IN-1.
           MOVE "C" TO SR-KEY
           RELEASE SR.
       IN-2.
           MOVE "A" TO SR-KEY
           RELEASE SR
           MOVE "B" TO SR-KEY
           RELEASE SR.
       OUT-1.
           RETURN SORTFILE AT END MOVE "Y" TO WS-EOF END-RETURN
           PERFORM UNTIL WS-EOF = "Y"
               DISPLAY SR-KEY
               RETURN SORTFILE AT END MOVE "Y" TO WS-EOF
               END-RETURN
           END-PERFORM.
       OUT-2.
           DISPLAY "DONE".
