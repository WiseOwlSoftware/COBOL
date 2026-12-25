      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-11-3
      *> rules: [2014-SR-13.18.40.2-11, SR-13.18.40.3-14]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_40_2-11-legal
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR11 (PICTURE clause). "the number of digit
      *> positions described by character-string-1 shall range from 1
      *> through 31." The first symbol of a floating insertion string is
      *> no digit position, each later one is: 33 currency symbols are
      *> 32 digit positions. Fails if only 9, Z and * are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3520.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC $(33).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
