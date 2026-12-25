      *>--- conformance-case
      *> id: pb5722-receive-into-alphanumeric-edited-refused
      *> rules: [2002-SR-A.2.5.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: comm-receive-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.5.2 SR2: "Identifier-1 shall reference a data item
      *> of category alphanumeric." The marked line breaks it: AE is
      *> alphanumeric-edited, not alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4RC3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10) VALUE "HELLO".
       01 NI PIC 9(3) VALUE 1.
       01 NE PIC ZZ9.
       01 AE PIC X/X.
       01 NA PIC N(5).
       01 NN PIC NN/NN.
       01 BO PIC 1(8).
       01 IX USAGE INDEX.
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
           RECEIVE
               CIN MESSAGE INTO MSG.
           RECEIVE CIN MESSAGE INTO
<<             AE.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
