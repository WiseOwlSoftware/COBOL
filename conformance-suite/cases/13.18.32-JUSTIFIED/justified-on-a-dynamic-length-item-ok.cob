      *>--- conformance-case
      *> id: justified-on-a-dynamic-length-item-ok
      *> rules: [2014-SR-13.18.32.2-4, SR-13.18.32.3-4, FMT-13.16.2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of justified-on-a-dynamic-length-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTDYN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X DYNAMIC LENGTH LIMIT 10.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
