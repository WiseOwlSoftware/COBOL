      *>--- conformance-case
      *> id: pb7522-control-footing-other-subscript
      *> rules: [2002-SR-13.16.15.2-3, 2002-SR-13.16.55.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7522 - a TYPE CONTROL FOOTING operand "shall be the
      *> same as one of the operands of the CONTROL clause"
      *> (§2002:13.16.55.2 SR10). K(J) is not K(I): the written reference
      *> is what names the control, and the two subscripts are different
      *> data items whatever values they hold.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7522C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb7522-control-held-2002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 K PIC X OCCURS 2.
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 CONTROL IS K(I).
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X SOURCE K(1).
       01 FT TYPE CONTROL FOOTING K(J) LINE PLUS 1.
          05 COLUMN 1 PIC X SOURCE K(1).
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-S SECTION.
           USE BEFORE REPORTING FT.
       CF-P.
           DISPLAY "CF " K(1) " " K(2) " " I
           IF I = 1
               MOVE 2 TO I
           ELSE
               MOVE 1 TO I
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "A" TO K(1)
           MOVE "Z" TO K(2)
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DL
           GENERATE DL
           MOVE "B" TO K(1)
           GENERATE DL
           DISPLAY "GENERATE " K(1) " " K(2) " " I
           TERMINATE R-1
           DISPLAY "TERMINATE " K(1) " " K(2) " " I
           CLOSE RPT
           STOP RUN.
