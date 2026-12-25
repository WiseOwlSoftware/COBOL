      *>--- conformance-case
      *> id: message-tag-refused-set-numeric-receiver-control
      *> rules: [SR-14.9.39.3-35]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of message-tag-refused-set-numeric-receiver: data-
      *> name-4 and data-name-5 are message-tag data items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDSETNUMERICREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       01 T2 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET T2 TO T
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDSETNUMERICREC.
