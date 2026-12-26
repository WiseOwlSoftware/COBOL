      *>--- conformance-case
      *> id: send-numeric-function-format-1-85-control
      *> rules: [1985-SR-XIV.3.6.3-6, 2002-SR-A.2.6.2-7]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014, intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> Control of send-numeric-function-format-1-85: the function of
      *> the format 1 SEND statement is an alphanumeric function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDFUNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND OUT-CD FROM FUNCTION UPPER-CASE (MSG)
           END-IF
           DISPLAY "DONE".
           STOP RUN.
