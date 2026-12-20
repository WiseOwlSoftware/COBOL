      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-9
      *> rules: [2002-GR-14.8.36.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR9 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTRNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC 9.
       WORKING-STORAGE SECTION.
       01  WS-I PIC 9.
       01  WS-EOF PIC X VALUE "N".
       01  SORT-KEY-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           PERFORM REL-PARA VARYING WS-I FROM 3 BY -1
               UNTIL WS-I = 0.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                   MOVE SORT-KEY TO SORT-KEY-E
                   DISPLAY SORT-KEY-E
               END-RETURN
           END-PERFORM.
       REL-PARA.
           MOVE WS-I TO SORT-KEY
           RELEASE SORT-REC.
