      *>--- conformance-case
      *> id: picture-locale-on-a-group-control
      *> rules: [2002-SR-13.16.38.2-1, 2014-SR-13.18.40.2-1,
      *>    SR-13.18.40.3-1, 2002-SR-13.16.38.2-5,
      *>    2014-SR-13.18.40.2-5, SR-13.18.40.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> The control of picture-locale-on-a-group: the group has no
      *> PICTURE clause, and an elementary item in it has the clause
      *> with the LOCALE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X.
           05  B PIC ZZ9 LOCALE SIZE IS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
