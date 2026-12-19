      *>--- conformance-case
      *> id: 2002-GR-14_8_30_3-6
      *> rules: [2002-GR-14.8.30.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.30.3 GR6 (RELEASE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR6: if the bytes released exceed record-name-1,
      *> the content of the bytes beyond its end are undefined; only
      *> bytes inside record-name-1 (SR-KEY) are portable; what the text
      *> leaves to the implementor, which this test does not show: "the
      *> content of the bytes that extend beyond the end of
      *> record-name-1 are undefined": what those bytes hold is left
      *> open. Also the test's SORT on an alphanumeric key reads the
      *> native collating sequence, which is left open (undefined:
      *> §2002:B.2 item 44); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR-SHORT.
           05 SR-KEY PIC X(5).
       01  SR-LONG PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "CHARL" TO SR-KEY
           RELEASE SR-SHORT
           MOVE "ALPHA" TO SR-KEY
           RELEASE SR-SHORT
           MOVE "BRAVO" TO SR-KEY
           RELEASE SR-SHORT.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SR-KEY
               END-RETURN
           END-PERFORM.
