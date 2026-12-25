*>--- conformance-case
*> id: message-tag-refused-initialize-replacing-numeric-control
*> rules: [SR-14.9.20.3-4]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> The control of
*> message-tag-refused-initialize-replacing-numeric:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDINITIALIZEREP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE T REPLACING MESSAGE-TAG DATA BY T
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDINITIALIZEREP-C.
