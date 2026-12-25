      *>--- conformance-case
      *> id: comm-purge-input-cd
      *> rules: [2002-SR-A.2.4.2-1, 1985-SR-XIV.3.4.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: comm-purge-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.4.2 SR1: "Cd-name-1 shall reference an output CD or
      *> input-output CD." The marked line breaks it: CIN is an input
      *> CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4PU1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD CIN FOR INPUT SYMBOLIC QUEUE IS IN-Q STATUS KEY IS IST.
       CD CIO FOR I-O SYMBOLIC TERMINAL IS IOT STATUS KEY IS IOS.
       CD COUT FOR OUTPUT DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1
           STATUS KEY IS OS.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE-P.
       NEVER-P.
           PURGE
<<             CIN.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
