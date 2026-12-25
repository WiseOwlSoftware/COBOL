      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-alphabet-control
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5, 2002-SR-8.4.5-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5, §2002:8.4.5 p5: the names of
      *> these types that a configuration section declares "may be
      *> referenced only by statements and entries either in that source
      *> element that contains a configuration section or in any source
      *> element contained within that source element". CFGONE and
      *> CFGTWO follow one another and neither contains the other; each
      *> references only its own names. X holds B, which is in the
      *> class; the alphabet, which is the program collating sequence,
      *> orders B before A.
      *> The control of SR-8_4_6_1-p4-class and SR-8_4_6_1-p4-alphabet.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL-ONE.
       SPECIAL-NAMES.
           ALPHABET AL-ONE IS "C" "B" "A"
           CLASS CL-ONE IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "B".
       01  Y PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CL-ONE DISPLAY "CLASS" END-IF
           IF X < Y DISPLAY "B FIRST" ELSE DISPLAY "A FIRST" END-IF
           CALL "CFGTWO"
           STOP RUN.
       END PROGRAM CFGONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL-TWO.
       SPECIAL-NAMES.
           ALPHABET AL-TWO IS "C" "B" "A"
           CLASS CL-TWO IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "B".
       01  Y PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X IS CL-TWO DISPLAY "CLASS" END-IF
           IF X < Y DISPLAY "B FIRST" ELSE DISPLAY "A FIRST" END-IF
           GOBACK.
       END PROGRAM CFGTWO.
