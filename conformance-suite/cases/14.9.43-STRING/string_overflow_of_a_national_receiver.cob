      *>--- conformance-case
      *> id: string_overflow_of_a_national_receiver
      *> rules: [GR-14.9.43.4-8, 2014-GR-14.9.39.3-8,
      *>    2002-GR-14.8.39.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.4 GR8 (§2014:14.9.39.3 GR8, §2002:14.8.39.3 GR8):
      *> the overflow exists if the pointer "is either less than one or
      *> exceeds the number of character positions in the data item
      *> referenced by identifier-3". R is national and has three
      *> character positions, whatever the number of its bytes.
      *> 1: AB- go to the positions 1 to 3; before C the pointer is 4,
      *>    so ON OVERFLOW is executed and the pointer stays 4.
      *> 2: the pointer is 4 before the first character: nothing goes.
      *> 3: XY fill the positions 2 and 3: no overflow, the pointer is 4.
      *> Fails if the pointer is compared with the number of bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNATOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC N(4) VALUE N"AB-C".
       01 R PIC N(3) VALUE N"...".
       01 P PIC 99 VALUE 1.
       01 P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           STRING S DELIMITED BY SIZE INTO R WITH POINTER P
               ON OVERFLOW DISPLAY "1 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "1 FITS"
           END-STRING
           IF R = N"AB-" DISPLAY "1 FILLED" END-IF
           PERFORM SHOW-P
           STRING N"X" DELIMITED BY SIZE INTO R WITH POINTER P
               ON OVERFLOW DISPLAY "2 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "2 FITS"
           END-STRING
           IF R = N"AB-" DISPLAY "2 UNCHANGED" END-IF
           PERFORM SHOW-P
           MOVE 2 TO P
           STRING N"XY" DELIMITED BY SIZE INTO R WITH POINTER P
               ON OVERFLOW DISPLAY "3 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "3 FITS"
           END-STRING
           IF R = N"AXY" DISPLAY "3 FILLED" END-IF
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE P TO P-E
           DISPLAY "POINTER " P-E.
