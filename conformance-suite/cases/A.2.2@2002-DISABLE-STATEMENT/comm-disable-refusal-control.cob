      *>--- conformance-case
      *> id: comm-disable-refusal-control
      *> rules: [2002-SR-A.2.2.2-1, 2002-SR-A.2.2.2-2,
      *>     2002-SR-A.2.2.2-3, 1985-SR-XIV.3.2.3-1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of a DISABLE statement whose CD does not suit
      *> its phrase (§2002:A.2.2.2 SR1 to SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4DOK.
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
<<             CIN.
           DISABLE INPUT TERMINAL
               CIN.
           DISABLE I-O TERMINAL
               CIO.
           DISABLE OUTPUT
               COUT.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
