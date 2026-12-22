      *>--- conformance-case
      *> id: 2014-GR-7_1-T1_9-flag-85-stage
      *> rules: [2014-GR-7.1-T1.9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Table 1 row 9 (§2014:7.1) gives FLAG-85 the compilation stage.
      *> The statement below exists only after REPLACE, a text
      *> manipulation statement, has been processed, so it is flagged
      *> only if the directive acts on the text that stage produces.
      *> Expected: NUMVAL ("123") is 123, edited by ZZZZ9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F85STG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(10) VALUE "123".
       01 X PIC 9(5).
       01 X-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           REPLACE ==XX1== BY ==COMPUTE X = FUNCTION NUMVAL(Y)==.
       >>FLAG-85 ALL ON
           XX1
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
