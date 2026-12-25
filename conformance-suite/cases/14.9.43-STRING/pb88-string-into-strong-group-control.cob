      *>--- conformance-case
      *> id: pb88-string-into-strong-group-control
      *> rules: [SR-14.9.43.3-6, 2014-SR-14.9.39.2-6,
      *>    2002-SR-14.8.39.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb88-string-into-strong-group: identifier-3 is not a
      *> strongly-typed group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRSTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF.
          05 SA PIC X(4).
          05 SB PIC X(4).
       01 ST TYPE ST-T.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED SIZE INTO ST.
           DISPLAY "DONE".
           STOP RUN.
