      *>--- conformance-case
      *> id: SR-14_9_51_3-20
      *> rules: [SR-14.9.51.3-20, 2014-FMT-14.9.47.1,
      *>    2014-SR-14.9.47.2-19]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR20 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "EOPTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE
           LINAGE IS 5 LINES WITH FOOTING AT 2.
       01  PREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-I     PIC 9 VALUE 0.
       01  FLAG-EOP PIC X VALUE "N".
       01  FLAG-EOP2 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFILE
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               MOVE "LINE A" TO PREC
               WRITE PREC AFTER ADVANCING 1 LINE
                   AT EOP MOVE "Y" TO FLAG-EOP
               END-WRITE
           END-PERFORM
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               MOVE "LINE B" TO PREC
               WRITE PREC AFTER ADVANCING 1 LINE
                   AT END-OF-PAGE MOVE "Y" TO FLAG-EOP2
               END-WRITE
           END-PERFORM
           CLOSE PFILE
           DISPLAY "EOP " FLAG-EOP
           DISPLAY "END-OF-PAGE " FLAG-EOP2
           STOP RUN.
