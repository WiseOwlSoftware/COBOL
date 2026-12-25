      *>--- conformance-case
      *> id: pb4604-entry-name-reserved-non-verb
      *> rules: [SR-8.3.2.1-1, SR-13.16.3-4, 2014-SR-8.9-T3,
      *>    2014-SR-8.3.1.1-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb4604-entry-name-reserved-non-verb-control
      *> source-format: fixed
      *>---
      *> TO stands in the list of reserved words of every edition
      *> (§1985:IV.8, §2002:8.9, §2014:8.9, §2023:8.9), so it is no
      *> data-name: the entry on the marked line has a reserved word
      *> where its entry-name stands. The control has a word of no list
      *> there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4604B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-G.
<<        05 TO PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD COMPILE"
           STOP RUN.
