      *>--- conformance-case
      *> id: 2014-SR-14_9_3_2-4-2
      *> rules: [2002-SR-14.8.3.2-4, 2014-SR-14.9.3.2-4, SR-14.9.3.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_3_2-4-2-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR4: the
      *> restricted data-pointer data-name-2 shall be restricted to the
      *> type of data-name-1. QA is restricted to TA and VB is of type
      *> TB. The control allocates an item of type TA. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALS4T.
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
<<         ALLOCATE VB RETURNING QA.
           STOP RUN.
