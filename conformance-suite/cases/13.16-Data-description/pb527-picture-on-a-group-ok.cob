      *>--- conformance-case
      *> id: pb527-picture-on-a-group-ok
      *> rules: [2002-SR-13.14.2-11, 2014-SR-13.16.2-11, SR-13.16.3-11,
      *>    SR-13.18.40.3-1, 2014-SR-13.18.40.2-1,
      *>    1985-GR-VI.5.3.4-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb527-picture-on-a-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB527NEGGROUPPIC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A  PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "QRS" TO G
           DISPLAY A
           STOP RUN.
