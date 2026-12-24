      *>--- conformance-case
      *> id: GR-8_5_2_5-4
      *> rules: [GR-8.5.2.5-4, GR-8.5.2.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.5 item 4: a boolean function is a data item of
      *> category boolean. BOOLEAN-OF-INTEGER (5, 4) is 0101
      *> (§2023:15.13). It is moved to a boolean item, compared with a
      *> boolean literal and used as an operand of B-AND: 1100 and 0101
      *> give 0100.
      *> Fails if the function is refused as a boolean item in one of
      *> the three places or is taken there as another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAGS   PIC 1(4) USAGE DISPLAY.
       01  RX      PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 4) TO FLAGS
           MOVE FLAGS TO RX
           DISPLAY RX
           IF FUNCTION BOOLEAN-OF-INTEGER(5, 4) = B"0101"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           COMPUTE FLAGS =
               B"1100" B-AND FUNCTION BOOLEAN-OF-INTEGER(5, 4)
           MOVE FLAGS TO RX
           DISPLAY RX
           STOP RUN.
