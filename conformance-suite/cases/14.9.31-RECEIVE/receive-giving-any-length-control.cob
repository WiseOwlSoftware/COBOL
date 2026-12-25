      *>--- conformance-case
      *> id: receive-giving-any-length-control
      *> rules: [SR-14.9.31.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> requires: [A.3-4]
      *>---
      *> The control of
      *> receive-giving-any-length:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVANY-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "RCVANYS" USING X.
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVANYS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       LINKAGE SECTION.
       01 B PIC X(5).
       PROCEDURE DIVISION USING B.
       MAIN-PARA.
           IF L = 1
               RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
       END PROGRAM RCVANYS.
       END PROGRAM RCVANY-C.
