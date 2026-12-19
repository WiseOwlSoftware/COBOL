      *>--- conformance-case
      *> id: SR-14_9_7_3-2
      *> rules: [SR-14.9.7.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.7.3 SR2 (COMMIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTSORT.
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
       01  WS-I   PIC 9.
       01  WS-EOF PIC X VALUE "N".
       01  SORT-KEY-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMMIT
           DISPLAY "BEFORE SORT"
           SORT SORT-FILE ON DESCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           COMMIT
           DISPLAY "AFTER SORT"
           STOP RUN.
       IN-PROC.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               MOVE WS-I TO SORT-KEY
               RELEASE SORT-REC
           END-PERFORM.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                   MOVE SORT-KEY TO SORT-KEY-E
                   DISPLAY SORT-KEY-E
               END-RETURN
           END-PERFORM.
