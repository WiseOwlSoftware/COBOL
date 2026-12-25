      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-alphabet
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a name that is not
      *>    declared for the program is found at compile time"}
      *> control: SR-8_4_6_1-p4-alphabet-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". The marked line
      *> of CFGTWO references the alphabet-name AL-ONE, which CFGONE
      *> declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-ONE IS "C" "B" "A"
           CLASS CL-ONE IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "B".
       01  T VALUE "BAC".
           05  E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CL-ONE DISPLAY "CLASS" END-IF
           SORT E ASCENDING KEY E COLLATING SEQUENCE IS AL-ONE
           DISPLAY T
           CALL "CFGTWO"
           STOP RUN.
       END PROGRAM CFGONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL-TWO IS "C" "B" "A"
           CLASS CL-TWO IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "B".
       01  T VALUE "BAC".
           05  E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CL-TWO DISPLAY "CLASS" END-IF
<<         SORT E ASCENDING KEY E COLLATING SEQUENCE IS AL-ONE
           DISPLAY T
           GOBACK.
       END PROGRAM CFGTWO.
