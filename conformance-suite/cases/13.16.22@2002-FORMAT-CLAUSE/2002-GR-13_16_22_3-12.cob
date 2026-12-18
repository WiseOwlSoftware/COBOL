      *>--- conformance-case
      *> id: 2002-GR-13_16_22_3-12
      *> rules: [2002-GR-13.16.22.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.3 GR12 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XFILE ASSIGN TO "FMTDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XFILE IS EXTERNAL
           FORMAT CHARACTER DATA.
       01  XREC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT XFILE
           MOVE "HELLO" TO XREC
           WRITE XREC
           CLOSE XFILE
           CALL "FMTSUB"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM FMTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XFILE ASSIGN TO "FMTDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XFILE IS EXTERNAL
           FORMAT CHARACTER DATA.
       01  XREC PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT XFILE
           READ XFILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY "REC=" XREC(1:5)
           END-READ
           CLOSE XFILE
           GOBACK.
       END PROGRAM FMTSUB.
