*>--- conformance-case
*> id: message-tag-refused-initialize-replacing-literal-control
*> rules: [SR-14.9.20.3-3]
*> accept: {from: 2023}
*> source-format: free
*> requires: [A.3-4]
*>---
*> The control of
*> message-tag-refused-initialize-replacing-literal:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTINITREP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 T2 USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE T REPLACING MESSAGE-TAG DATA BY T2
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MTINITREP-C.
