      *>--- conformance-case
      *> id: SR-14_9_40_3-1
      *> rules: [SR-14.9.40.3-1, GR-8.1.4-p1, 2014-SR-14.9.36.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR1 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA FOR ALPHANUMERIC IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               COLLATING SEQUENCE IS REV-ALPHA
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "A" TO SORT-KEY
           RELEASE SORT-REC
           MOVE "B" TO SORT-KEY
           RELEASE SORT-REC
           MOVE "C" TO SORT-KEY
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-KEY
               END-RETURN
           END-PERFORM.
