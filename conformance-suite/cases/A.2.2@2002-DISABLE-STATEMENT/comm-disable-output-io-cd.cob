      *>--- conformance-case
      *> id: comm-disable-output-io-cd
      *> rules: [2002-SR-A.2.2.2-3, 1985-SR-XIV.3.2.3-3]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: comm-disable-refusal-control-output
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.2.2 SR3: "Cd-name-1 shall reference an output CD
      *> when the OUTPUT phrase is specified." The marked line breaks
      *> it: CIO is an input-output CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4D5.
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
           DISABLE INPUT
               CIN.
           DISABLE I-O TERMINAL
               CIO.
           DISABLE OUTPUT
<<             CIO.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
