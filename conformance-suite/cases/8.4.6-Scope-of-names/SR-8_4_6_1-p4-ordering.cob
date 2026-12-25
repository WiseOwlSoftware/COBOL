      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-ordering
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a name that is not
      *>    declared for the program is found at compile time"}
      *> control: SR-8_4_6_1-p4-ordering-control
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". The marked line
      *> of CFGTWO references OT-ONE, which CFGONE declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT-ONE IS SUITE-ORDER-TABLE.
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
           ORDER TABLE OT-TWO IS SUITE-ORDER-TABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION STANDARD-COMPARE (X "ABC"
<<             OT-ONE) = "="
               DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           GOBACK.
       END PROGRAM CFGTWO.
