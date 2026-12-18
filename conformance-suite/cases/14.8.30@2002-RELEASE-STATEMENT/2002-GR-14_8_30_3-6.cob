      *>--- conformance-case
      *> id: 2002-GR-14_8_30_3-6
      *> rules: [2002-GR-14.8.30.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.30.3 GR6 (RELEASE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: When a shorter record-name-1 is released and the
      *> record is later RETURNed, what content must the bytes beyond
      *> record-name-1 have? The rule leaves it undefined, so no
      *> displayed value follows. Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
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
