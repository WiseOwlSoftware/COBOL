      *>--- conformance-case
      *> id: set-address-non-based-control
      *> rules: [SR-14.9.39.3-18, GR-14.9.39.4-13,
      *>    2014-SR-14.9.35.2-18, 2002-SR-14.8.35.2-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of set-address-non-based: data-name-1 is a based data
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET ADDRESS OF W TO P.
           DISPLAY "DONE"
           STOP RUN.
