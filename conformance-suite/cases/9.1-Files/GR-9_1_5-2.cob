      *>--- conformance-case
      *> id: GR-9_1_5-2
      *> rules: [GR-9.1.5-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.5 GR2 (Files). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GFILE ASSIGN TO "GFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD GFILE IS GLOBAL.
       01 GREC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT GFILE
           CALL "INNERW"
           CLOSE GFILE
           OPEN INPUT GFILE
           READ GFILE
               AT END DISPLAY "EOF-OUTER"
               NOT AT END DISPLAY GREC(1:5)
           END-READ
           CALL "INNERR"
           CLOSE GFILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERW.
       PROCEDURE DIVISION.
           MOVE "FIRST" TO GREC
           WRITE GREC
           MOVE "SECOND" TO GREC
           WRITE GREC
           EXIT PROGRAM.
       END PROGRAM INNERW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERR.
       PROCEDURE DIVISION.
           READ GFILE
               AT END DISPLAY "EOF-INNER"
               NOT AT END DISPLAY GREC(1:6)
           END-READ
           CALL "INNERX"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERX.
       PROCEDURE DIVISION.
           READ GFILE
               AT END DISPLAY "EOF-DEEP"
               NOT AT END DISPLAY "MORE"
           END-READ
           EXIT PROGRAM.
       END PROGRAM INNERX.
       END PROGRAM INNERR.
       END PROGRAM OUTERP.
