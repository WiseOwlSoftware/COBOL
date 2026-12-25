      *>--- conformance-case
      *> id: 2002-GR-14_5_8-5-2
      *> rules: [2002-GR-14.5.8-5, 2014-GR-14.6.8.4-p1,
      *>    2002-GR-14.8.24.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.8 GR5 (§2014:14.6.8.4 likewise): the data is "aligned
      *> at the leftmost character position in the data item with space
      *> fill or truncation to the right". National and national-edited
      *> receivers take data that is shorter and data that is longer,
      *> and JUSTIFIED aligns at the right. Fails if a kind of receiver
      *> is aligned at the right, is not filled with spaces or loses
      *> its leftmost characters.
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
           MOVE N"AB" TO NE
           IF NE = N"AB   " DISPLAY "NATED FILL OK"
           ELSE DISPLAY "NATED BAD" END-IF
           MOVE N"ABCDEF" TO NE
           IF NE = N"AB CD" DISPLAY "NATED TRUNC OK"
           ELSE DISPLAY "NATED BAD" END-IF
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
