      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-3
      *> rules: [2002-SR-14.8.36.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR3 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR-REC.
           05 SR-KEY PIC N(1).
           05 SR-TAG PIC X(1).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X(1) VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE N"b" TO SR-KEY
           MOVE "1" TO SR-TAG
           RELEASE SR-REC
           MOVE N"B" TO SR-KEY
           MOVE "2" TO SR-TAG
           RELEASE SR-REC
           MOVE N"a" TO SR-KEY
           MOVE "3" TO SR-TAG
           RELEASE SR-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SR-TAG
               END-RETURN
           END-PERFORM.
