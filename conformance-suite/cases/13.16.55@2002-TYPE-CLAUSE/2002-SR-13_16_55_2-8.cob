      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-8
      *> rules: [2002-SR-13.16.55.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR8 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program DISPLAYs the unedited numeric items PX, PY and WS-LEN;
      *> the suite's portability rules forbid this because 14.9.11.4 GR1
      *> leaves their device form to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "PFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE.
       01  PREC TYPE POINT-T.
       WORKING-STORAGE SECTION.
       01  POINT-T TYPEDEF.
           05  PX PIC 9(3).
           05  PY PIC 9(3).
       01  WS-A PIC X(3) VALUE SPACES.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFILE
           MOVE 12 TO PX OF PREC
           MOVE 345 TO PY OF PREC
           WRITE PREC
           CLOSE PFILE
           OPEN INPUT PFILE
           READ PFILE
               AT END DISPLAY "EOF"
           END-READ
           MOVE PX OF PREC TO WS-A
           DISPLAY WS-A
           MOVE PY OF PREC TO WS-A
           DISPLAY WS-A
           MOVE FUNCTION LENGTH (PREC) TO WS-LEN-E
           DISPLAY WS-LEN-E
           CLOSE PFILE
           STOP RUN.
