      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-locale
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a name that is not
      *>    declared for the program is found at compile time"}
      *> control: SR-8_4_6_1-p4-locale-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". The marked line
      *> of CFGTWO references LC-ONE, which CFGONE declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LC-ONE IS SUITE-LOCALE.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CFGTWO"
           STOP RUN.
       END PROGRAM CFGONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LC-TWO IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3).
       01  D PIC X(8) VALUE "20200131".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (
<<             FUNCTION LOCALE-DATE (D LC-ONE)) TO N
           IF N > 0 DISPLAY "DATE" ELSE DISPLAY "NONE" END-IF
           GOBACK.
       END PROGRAM CFGTWO.
