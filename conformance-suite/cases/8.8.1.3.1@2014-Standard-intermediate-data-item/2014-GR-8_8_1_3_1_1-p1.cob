      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_1-p1
      *> rules: [2014-GR-8.8.1.3.1.1-p1, 2002-GR-8.8.1.3.1.1-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.1 p1 (§2002:8.8.1.3.1.1 p1): the magnitude of a
      *> standard intermediate data item is zero or from 10**-999
      *> through 10**1000 - 10**968 "inclusive, with a precision of 32
      *> decimal digits".
      *> MAX: B31 * 10 + 9 is 32 nines, and that times 10**968 is
      *> 10**1000 - 10**968, the greatest value. It is held: divided by
      *> 10**968 and less B31 * 10 it gives 9.
      *> OVER: twice that value is outside the range: a size error.
      *> MIN: 10**-999, the least magnitude, is held: times 0 it is 0.
      *> UNDER: nine tenths of it is outside the range: a size error.
      *> Fails if an end of the range is refused, or a value past it is
      *> held.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIDIBND.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B31 PIC 9(31) VALUE 9999999999999999999999999999999.
       01 T   PIC 9(28) VALUE 1000000000000000000000000000.
       01 S   PIC V9(27) VALUE .000000000000000000000000001.
       01 R   PIC 9 VALUE 7.
       01 E   PIC X.
       PROCEDURE DIVISION.
      *> T is 10**27; T**32 * T**3 is 10**945; * 10**23 is 10**968.
           COMPUTE R = (((B31 * 10 + 9)
               * ((((T ** 4) ** 4) ** 2) * (T ** 3)
               * 100000000000000000000000))
               / ((((T ** 4) ** 4) ** 2) * (T ** 3)
               * 100000000000000000000000))
               - B31 * 10
               ON SIZE ERROR DISPLAY "MAX SIZE ERROR"
               NOT ON SIZE ERROR
                   MOVE R TO E
                   DISPLAY "MAX " E
           END-COMPUTE
           COMPUTE R = (B31 * 10 + 9)
               * ((((T ** 4) ** 4) ** 2) * (T ** 3)
               * 100000000000000000000000) * 2 * 0
               ON SIZE ERROR DISPLAY "OVER SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "OVER NO SIZE ERROR"
           END-COMPUTE
           COMPUTE R = ((((S ** 4) ** 4) ** 2) * (S ** 4)) * S * 0
               ON SIZE ERROR DISPLAY "MIN SIZE ERROR"
               NOT ON SIZE ERROR
                   MOVE R TO E
                   DISPLAY "MIN " E
           END-COMPUTE
           COMPUTE R = ((((S ** 4) ** 4) ** 2) * (S ** 4)) * S * .9
               ON SIZE ERROR DISPLAY "UNDER SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "UNDER NO SIZE ERROR"
           END-COMPUTE
           STOP RUN.
