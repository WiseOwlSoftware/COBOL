      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-12
      *> rules: [2002-SR-14.8.36.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR12 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC              PIC X(5).
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY          PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE "PEACH" TO REL-REC
           WRITE REL-REC
           MOVE "APPLE" TO REL-REC
           WRITE REL-REC
           MOVE "MANGO" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING REL-FILE
               OUTPUT PROCEDURE IS SHOW-SORTED
           STOP RUN.
       SHOW-SORTED.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-REC
               END-RETURN
           END-PERFORM.
