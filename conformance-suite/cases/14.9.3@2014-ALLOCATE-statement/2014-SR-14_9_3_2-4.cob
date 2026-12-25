      *>--- conformance-case
      *> id: 2014-SR-14_9_3_2-4
      *> rules: [2002-SR-14.8.3.2-4, 2014-SR-14.9.3.2-4, SR-14.9.3.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_3_2-4-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.3.3 (§2014:14.9.3.2, §2002:14.8.3.2) SR4: where
      *> data-name-2 is a restricted data-pointer, data-name-1 shall be
      *> specified. The statement writes CHARACTERS. The control names a
      *> based item of the type. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALS4C.
      *> Refused (COBOL0869): data-name-1 is not specified.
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
<<         ALLOCATE 4 CHARACTERS RETURNING QA.
           STOP RUN.
