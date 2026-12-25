*>--- conformance-case
*> id: message-tag-refused-strong-group-ordering-control
*> rules: [SR-8.8.4.2.3-4]
*> accept: {from: 2023}
*> requires: [A.3-4]
*> source-format: free
*>---
*> The control of
*> message-tag-refused-strong-group-ordering:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTAGSGORD-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3).
          05 TGT USAGE MESSAGE-TAG.
       01 G1 TYPE TG.
       01 G2 TYPE TG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO TGA OF G1
           MOVE "ABD" TO TGA OF G2
           IF G1 = G2 DISPLAY "X" END-IF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MTAGSGORD-C.
