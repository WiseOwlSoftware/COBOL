      *>--- conformance-case
      *> id: GR-14_8_3_3-L3_2
      *> rules: [GR-14.8.3.3-L3.2, 2014-FMT-13.16.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3, "Additionally" 2): "A bit group item matches an
      *> elementary boolean data item of usage bit described with the
      *> same number of boolean positions." The bit group R-GRP is the
      *> receiving operand and RET, 8 positions, the sending one. Its
      *> value 10100101 comes home as 1010 and 0101; both items hold
      *> zeros before. Fails if a bit group is refused as the receiving
      *> operand or does not get the positions in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R-GRP GROUP-USAGE BIT.
           05  R-A        PIC 1(4) USAGE BIT.
           05  R-B        PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION.
           MOVE B"0000" TO R-A
           MOVE B"0000" TO R-B
           CALL "SUBPG" RETURNING R-GRP
           IF R-A = B"1010" DISPLAY "1010" ELSE DISPLAY "A WRONG"
           END-IF
           IF R-B = B"0101" DISPLAY "0101" ELSE DISPLAY "B WRONG"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  RET            PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING RET.
           MOVE B"10100101" TO RET
           GOBACK.
       END PROGRAM SUBPG.
       END PROGRAM MAINPG.
