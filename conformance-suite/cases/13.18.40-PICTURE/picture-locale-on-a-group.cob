      *>--- conformance-case
      *> id: picture-locale-on-a-group
      *> rules: [2002-SR-13.16.38.2-1, 2014-SR-13.18.40.2-1,
      *>    SR-13.18.40.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: picture-locale-on-a-group-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR1, under ALL FORMATS: "The PICTURE clause
      *> may be specified only at the elementary level"
      *> (§2014:13.18.40.2 SR1 and §2002:13.16.38.2 SR1 the same). The
      *> clause of the group G is of format 2, the one with the LOCALE
      *> phrase. A compiler that checks the level for format 1 only
      *> takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G PIC ZZ9 LOCALE SIZE IS 5.
           05  A PIC X.
           05  B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
