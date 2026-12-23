      *>--- conformance-case
      *> id: SR-14_9_40_3-2
      *> rules: [SR-14.9.40.3-2, 2014-SR-14.9.36.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR2 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT-ALPHA FOR NATIONAL IS N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SR-KEY PIC N.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               COLLATING SEQUENCE FOR NATIONAL IS NAT-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE N"A" TO SR-KEY
           RELEASE SORT-REC
           MOVE N"C" TO SR-KEY
           RELEASE SORT-REC
           MOVE N"B" TO SR-KEY
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM SHOW-KEY
               END-RETURN
           END-PERFORM.
       SHOW-KEY.
           EVALUATE SR-KEY
               WHEN N"A" DISPLAY "A"
               WHEN N"B" DISPLAY "B"
               WHEN N"C" DISPLAY "C"
               WHEN OTHER DISPLAY "?"
           END-EVALUATE.
