      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-27-2-control
      *> rules: [SR-14.9.39.3-27, 2014-SR-14.9.35.2-27,
      *>    2002-SR-14.8.35.2-26]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> Control of 2014-SR-14_9_35_2-27-2: the item is a data-pointer,
      *> which holds a saved locale.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR27PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       01 DP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO NULL
           SET DP TO LOCALE LC_ALL
           SET LOCALE LC_ALL TO DP
           DISPLAY "DONE"
           STOP RUN.
