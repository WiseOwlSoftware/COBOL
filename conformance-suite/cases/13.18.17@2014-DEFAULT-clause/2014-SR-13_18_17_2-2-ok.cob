      *>--- conformance-case
      *> id: 2014-SR-13_18_17_2-2-ok
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2,
      *>    2002-SR-13.16.16.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_17_2-2: the same program without the
      *> violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2135D7737.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(2) VALUE "AB".
       01 WS-N PIC 9(2) VALUE 12.
<<     01 SUBJ PIC 9(2) DEFAULT WS-N.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
