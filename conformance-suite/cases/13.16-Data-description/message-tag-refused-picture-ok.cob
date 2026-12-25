*>--- conformance-case
*> id: message-tag-refused-picture-ok
*> rules: [SR-13.16.3-8]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> The control of message-tag-refused-picture:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDPICTURE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDPICTURE-C.
