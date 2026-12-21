      *>--- conformance-case
      *> id: 2002-GR-14_5_8-5-2
      *> rules: [2002-GR-14.5.8-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.8 GR5 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w4 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGN5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NA   PIC N(4).
       01 NB   PIC N(2).
       01 NE   PIC NNBNN.
       01 XE   PIC XXBXX.
       01 XEW  PIC XX/X.
       01 XJ   PIC X(5) JUSTIFIED RIGHT.
       01 XJT  PIC X(3) JUSTIFIED RIGHT.
       01 NJ   PIC N(4) JUSTIFIED RIGHT.
       01 AJ   PIC A(4) JUST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"AB" TO NA
           IF NA = N"AB  " DISPLAY "NAT FILL OK" ELSE DISPLAY "NAT BAD"
           END-IF
           MOVE N"ABCD" TO NB
           IF NB = N"AB" DISPLAY "NAT TRUNC OK" ELSE DISPLAY "NAT BAD"
           END-IF
           MOVE "XY" TO NA
           IF NA = N"XY  " DISPLAY "NAT CONV OK" ELSE DISPLAY "NAT BAD"
           END-IF
           MOVE N"ABCD" TO NE
           IF NE = N"AB CD" DISPLAY "NATED OK" ELSE DISPLAY "NATED BAD"
           END-IF
           MOVE "ABC" TO XE
           DISPLAY "[" XE "]"
           MOVE "ABCDE" TO XEW
           DISPLAY "[" XEW "]"
           MOVE "AB" TO XJ
           DISPLAY "[" XJ "]"
           MOVE "ABCDE" TO XJT
           DISPLAY "[" XJT "]"
           MOVE N"AB" TO NJ
           IF NJ = N"  AB" DISPLAY "NAT JUST OK" ELSE DISPLAY "NAT BAD"
           END-IF
           MOVE "XY" TO AJ
           DISPLAY "[" AJ "]"
           STOP RUN.
