      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-8
      *> rules: [2002-SR-13.16.55.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR8 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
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
       01  WS-LEN PIC 9.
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
           DISPLAY PX OF PREC
           DISPLAY PY OF PREC
           MOVE FUNCTION LENGTH (PREC) TO WS-LEN
           DISPLAY WS-LEN
           CLOSE PFILE
           STOP RUN.
