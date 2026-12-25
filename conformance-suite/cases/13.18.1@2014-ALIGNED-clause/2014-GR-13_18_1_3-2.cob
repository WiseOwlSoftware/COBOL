      *>--- conformance-case
      *> id: 2014-GR-13_18_1_3-2
      *> rules: [2014-GR-13.18.1.3-2, GR-13.18.1.4-2,
      *>    2002-GR-13.16.1.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.1.3 GR2 (§2023:13.18.1.4 GR2, §2002:13.16.1.3
      *> GR2): "An ALIGNED clause specified for a multiple-occurrence
      *> data item applies to each occurrence of that item." The item is
      *> a bit group of two bits that occurs three times. H has the
      *> first byte, and each occurrence of T begins one of its own, so
      *> TB has four bytes.
      *> Fails if only the first occurrence of the group is aligned,
      *> which makes two bytes, or if none is, which makes one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGGR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 H PIC 1 USAGE BIT.
          05 T GROUP-USAGE BIT OCCURS 3 ALIGNED.
             10 T1 PIC 1(2).
       PROCEDURE DIVISION.
           MOVE B"1" TO H
           MOVE B"11" TO T1 (1)
           MOVE B"10" TO T1 (2)
           MOVE B"01" TO T1 (3)
           IF FUNCTION BYTE-LENGTH (TB) = 4
               DISPLAY "FOUR BYTES"
           ELSE
               DISPLAY "NOT FOUR BYTES"
           END-IF
           IF H = B"1" AND T1 (1) = B"11" AND T1 (2) = B"10"
                   AND T1 (3) = B"01"
               DISPLAY "EACH VALUE IS KEPT"
           ELSE
               DISPLAY "A VALUE IS LOST"
           END-IF
           STOP RUN.
