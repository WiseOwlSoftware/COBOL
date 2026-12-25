      *>--- conformance-case
      *> id: suite14_collating_sequence_of_one_class
      *> rules: [GR-12.3.6.4-9, 2014-GR-12.3.5.3-9, 2002-GR-12.2.5.3-9,
      *>    FMT-12.3.6.2,
      *>    2014-FMT-12.3.5.1,
      *>    2002-FMT-12.2.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.5.3 GR9: "When alphabet-name-1 is not specified, the
      *> initial alphanumeric program collating sequence is the native
      *> alphanumeric collating sequence"
      *> Each program names an alphabet for one class only, and in it A
      *> and B share a position. The class without an alphabet keeps the
      *> native sequence, in which they are distinct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHUPE5E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "A" ALSO "B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 N PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X = "B" DISPLAY "1 ALPHANUMERIC A = B"
           ELSE DISPLAY "1 ALPHANUMERIC DISTINCT" END-IF
           IF N = N"B" DISPLAY "1 NATIONAL A = B"
           ELSE DISPLAY "1 NATIONAL DISTINCT" END-IF
           CALL "WHUPE5E2"
           STOP RUN.
       END PROGRAM WHUPE5E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHUPE5E2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
           FOR NATIONAL IS NL.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS N"A" ALSO N"B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 N PIC N VALUE N"A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X = "B" DISPLAY "2 ALPHANUMERIC A = B"
           ELSE DISPLAY "2 ALPHANUMERIC DISTINCT" END-IF
           IF N = N"B" DISPLAY "2 NATIONAL A = B"
           ELSE DISPLAY "2 NATIONAL DISTINCT" END-IF
           EXIT PROGRAM.
       END PROGRAM WHUPE5E2.
