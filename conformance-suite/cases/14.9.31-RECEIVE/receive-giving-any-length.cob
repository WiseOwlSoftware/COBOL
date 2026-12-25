      *>--- conformance-case
      *> id: receive-giving-any-length
      *> rules: [SR-14.9.31.3-2]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: receive-giving-any-length-control
      *>---
      *> The leg of §2023:14.9.31.3 SR2: the ANY LENGTH clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVANY.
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
       01 B PIC X ANY LENGTH.
       PROCEDURE DIVISION USING B.
       MAIN-PARA.
           IF L = 1
<<             RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
       END PROGRAM RCVANYS.
       END PROGRAM RCVANY.
