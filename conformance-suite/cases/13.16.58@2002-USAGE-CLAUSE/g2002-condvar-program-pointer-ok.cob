      *>--- conformance-case
      *> id: g2002-condvar-program-pointer-ok
      *> rules: [2002-SR-13.16.58.2-10, 2014-SR-13.18.60.2-11,
      *>    SR-13.18.60.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-condvar-program-pointer: no condition-name
      *> follows the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UR04C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
