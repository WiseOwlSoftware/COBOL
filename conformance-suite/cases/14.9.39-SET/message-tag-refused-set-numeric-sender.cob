      *>--- conformance-case
      *> id: message-tag-refused-set-numeric-sender
      *> rules: [SR-14.9.39.3-35]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: message-tag-refused-set-numeric-sender-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR35. Data-name-5 of the marked SET statement
      *> is a numeric item; data-name-4 is a message-tag data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETMTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET T TO N
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM SETMTN.
