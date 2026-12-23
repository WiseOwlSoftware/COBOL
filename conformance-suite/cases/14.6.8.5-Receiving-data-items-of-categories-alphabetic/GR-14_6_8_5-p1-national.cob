      *>--- conformance-case
      *> id: GR-14_6_8_5-p1-national
      *> rules: [GR-14.6.8.5-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.8.5 (GR-14.6.8.5-p1): "The data in the sending
      *> operand is transferred, after any necessary conversion, to
      *> the receiving character positions and ..."
      *> National, edited and JUSTIFIED receivers: a wrong alignment
      *> prints BAD or other brackets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALIGN5-F2.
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
