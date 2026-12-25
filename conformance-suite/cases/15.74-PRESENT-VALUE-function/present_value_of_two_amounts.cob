      *>--- conformance-case
      *> id: present_value_of_two_amounts
      *> rules: [AR-15.74.3-1, 2014-AR-15.69.2-1, 2002-AR-15.61.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-AR-15_69_2-1: both amounts are of class
      *> numeric. At the rate 0 the value is their sum, 200
      *> (§2023:15.74.4 RV1).
      *> Fails if a second amount is refused or left out of the sum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVTWOAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3) VALUE "100".
       01 B PIC 9(3) VALUE 100.
       01 R PIC 9(6)V99.
       01 RE PIC Z(5)9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED = FUNCTION PRESENT-VALUE(0 100 B)
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
