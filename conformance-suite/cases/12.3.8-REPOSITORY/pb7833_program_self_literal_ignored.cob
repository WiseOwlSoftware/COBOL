      *>--- conformance-case
      *> id: pb7833_program_self_literal_ignored
      *> rules: [SR-12.3.8.3-15, 2014-SR-12.3.7.2-15,
      *>    2002-SR-12.2.7.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR15 (§2014:12.3.7.2,
      *> §2002:12.2.7.2): a specifier of the program that contains it
      *> is ignored, so its literal, which names no program, breaks no
      *> rule. The program calls itself twice and displays DEEP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M8 RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7833M8 AS "NOWHERE-EXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N
           IF N < 3 CALL PB7833M8 ELSE DISPLAY "DEEP" END-IF
           GOBACK.
       END PROGRAM PB7833M8.
