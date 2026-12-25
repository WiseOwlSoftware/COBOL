      *>--- conformance-case
      *> id: string-into-group-inside-strong-group-control
      *> rules: [SR-14.9.43.3-6, 2014-SR-14.9.39.2-6,
      *>    2002-SR-14.8.39.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of string-into-group-inside-strong-group: identifier-3
      *> is the elementary item of that group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRSGIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 SG.
             10 SA PIC X(4).
       01 ST TYPE ST-T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACES TO SA OF ST
           STRING "AB" DELIMITED BY SIZE INTO SA OF ST
           DISPLAY SA OF ST
           STOP RUN.
