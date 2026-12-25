      *>--- conformance-case
      *> id: message-tag-refused-set-numeric-sender-control
      *> rules: [SR-14.9.39.3-35]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of message-tag-refused-set-numeric-sender: data-name-5
      *> is a message-tag data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETMTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET T TO U
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM SETMTN.
