      *>--- conformance-case
      *> id: 2014-SR-14_9_3_2-4-2-ok
      *> rules: [2002-SR-14.8.3.2-4, 2014-SR-14.9.3.2-4, SR-14.9.3.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_3_2-4-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALS4T-C.
      *> Refused (COBOL0869): QA is restricted to another type.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF.
          05 F PIC 9(4).
       01 TB TYPEDEF.
          05 F PIC 9(4).
       01 PA TYPEDEF USAGE POINTER TO TA.
       01 QA TYPE PA.
       01 VA TYPE TA BASED.
       01 VB TYPE TB BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           ALLOCATE VA RETURNING QA.
           STOP RUN.
