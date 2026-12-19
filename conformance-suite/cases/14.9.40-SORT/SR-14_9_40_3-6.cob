      *>--- conformance-case
      *> id: SR-14_9_40_3-6
      *> rules: [SR-14.9.40.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR6 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.40.3 SR6e) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR1.
           05  SR1-PRE   PIC X(7).
           05  SR1-KEY   PIC X(3).
       01  SR2           PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF        PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR1-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "AAAAAAACCC" TO SR2
           RELEASE SR2
           MOVE "CCCCCCCAAA" TO SR2
           RELEASE SR2
           MOVE "BBBBBBBBBB" TO SR2
           RELEASE SR2.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SR2
               END-RETURN
           END-PERFORM.
