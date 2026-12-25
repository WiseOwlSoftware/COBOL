      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-ordering-control
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". CFGONE and
      *> CFGTWO follow one another and neither contains the other;
      *> CFGTWO references its own name, and so does CFGIN, which it
      *> contains. A string is equal to itself in
      *> every ordering.
      *> The control of SR-8_4_6_1-p4-ordering.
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
               OT-TWO) = "="
               DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF
           CALL "CFGIN"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION STANDARD-COMPARE (Y "ABC"
               OT-TWO) = "="
               DISPLAY "CONTAINED EQUAL"
           ELSE DISPLAY "CONTAINED UNEQUAL" END-IF
           GOBACK.
       END PROGRAM CFGIN.
       END PROGRAM CFGTWO.
