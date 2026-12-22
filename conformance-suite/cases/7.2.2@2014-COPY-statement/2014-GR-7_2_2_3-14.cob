      *>--- conformance-case
      *> id: 2014-GR-7_2_2_3-14
      *> rules: [2014-GR-7.2.2.3-14]
      *> files: [c14a.cpy, c14c.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.3 GR14: COPY REPLACING that produces a SOURCE
      *> FORMAT directive is refused (COBOL2574, reported in the library
      *> text).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       COPY c14a REPLACING LEADING ==QQ== BY ==>>==.
       DISPLAY "A".
       STOP RUN.
