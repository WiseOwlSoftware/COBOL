      *>--- conformance-case
      *> id: c13d-occurs-capacity-name-defined
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-capacity-name-defined-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR30: data-name-3 shall not be defined
      *> elsewhere in the source element. C is also a level-01 item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D423.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC 9.
       01  R.
<<         05 T PIC X OCCURS DYNAMIC CAPACITY IN C.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
