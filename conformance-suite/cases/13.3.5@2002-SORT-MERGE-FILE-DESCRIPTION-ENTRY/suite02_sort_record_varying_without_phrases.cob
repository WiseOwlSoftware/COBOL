      *>--- conformance-case
      *> id: suite02_sort_record_varying_without_phrases
      *> rules: [2002-FMT-13.3.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.3.5.1: in an SD entry the FROM, TO and DEPENDING
      *> phrases of RECORD IS VARYING IN SIZE are optional. The two
      *> record descriptions give the sizes three and six, and each
      *> record comes back from the sort with its characters. A
      *> compiler that asks for one of the phrases refuses the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SVB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "s02svbs.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD IS VARYING IN SIZE.
       01  S-REC.
           05  S-KEY PIC 9.
           05  S-TWO PIC X(2).
       01  L-REC.
           05  L-KEY PIC 9.
           05  L-FIVE PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY S-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE 2 TO L-KEY
           MOVE "BCDEF" TO L-FIVE
           RELEASE L-REC
           MOVE 1 TO S-KEY
           MOVE "AA" TO S-TWO
           RELEASE S-REC.
       OUT-P.
           PERFORM UNTIL W-END = "Y"
               RETURN SW
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM SHOW-P
               END-RETURN
           END-PERFORM.
       SHOW-P.
           IF S-KEY = 1
               DISPLAY "SHORT " S-TWO
           ELSE
               DISPLAY "LONG " L-FIVE
           END-IF.
