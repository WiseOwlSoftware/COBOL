*>--- conformance-case
*> id: message-tag-refused-value-clause-ok
*> rules: [SR-13.18.63.3-9, SR-13.16.3-10]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> The control of message-tag-refused-value-clause:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDVALUECLA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CONTINUE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDVALUECLA-C.
