      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-14
      *> rules: [2002-GR-14.8.36.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR14 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTGIV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SRTWK".
           SELECT REL-FILE ASSIGN TO "RELOUT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X(5).
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO REL-KEY
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS GEN-PARA
               GIVING REL-FILE
           DISPLAY "KEY " REL-KEY
           OPEN INPUT REL-FILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ REL-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY REL-KEY " " REL-REC
               END-READ
           END-PERFORM
           CLOSE REL-FILE
           STOP RUN.
       GEN-PARA.
           MOVE "CHERY" TO SORT-REC
           RELEASE SORT-REC
           MOVE "APPLE" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BERRY" TO SORT-REC
           RELEASE SORT-REC.
