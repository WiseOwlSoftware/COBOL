      *>--- conformance-case
      *> id: send-input-cd-85-control
      *> rules: [1985-SR-XIV.3.6.3-1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> Control of send-input-cd-85: cd-name-1 is an output CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDINCD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  IN-CD FOR OUTPUT.
       01  IN-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND IN-CD FROM MSG WITH EMI
           END-IF
           DISPLAY "DONE".
           STOP RUN.
