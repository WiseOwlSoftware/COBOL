      *>--- conformance-case
      *> id: validate_varying_counter_beyond_99999
      *> rules: [GR-13.18.64.4-1, 2014-GR-13.18.64.3-1,
      *>    2002-GR-13.16.62.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.4 GR1 (§2014:13.18.64.3 GR1, §2002:13.16.62.3
      *> GR1): the temporary integer data item "shall be large enough
      *> to contain the maximum expected value." In a VALIDATE
      *> statement K is 99999, 100000 and 100001 for the three
      *> occurrences. AMT is valid when it is equal to K. The first
      *> record holds these values: no error. The second holds what a
      *> counter of five digits would have, 99999, 0 and 1: the second
      *> and the third element are in error. Fails if the counter has
      *> five digits or two bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALVBIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  ROW OCCURS 3 VARYING J, K FROM 99999.
               10  AMT PIC 9(6) INVALID WHEN AMT(J) NOT = K.
       01  STAT.
           05  S PIC X OCCURS 3
                 VALIDATE-STATUS "E" WHEN ERROR FOR AMT
                 VALIDATE-STATUS "V" WHEN NO ERROR FOR AMT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "099999100000100001" TO REC
           VALIDATE REC
           DISPLAY "FIRST  " STAT
           MOVE "099999000000000001" TO REC
           VALIDATE REC
           DISPLAY "SECOND " STAT
           STOP RUN.
