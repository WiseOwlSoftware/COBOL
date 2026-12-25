      *>--- conformance-case
      *> id: comm-receive-refusal-control
      *> rules: [2002-SR-A.2.5.2-1, 2002-SR-A.2.5.2-2]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused RECEIVE operands of
      *> §2002:A.2.5.2. The last RECEIVE names a group item: "an
      *> alphanumeric group item has class and category alphanumeric"
      *> (§2002:8.5.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4RCOK.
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
       01 GRP.
          05 G1 PIC X(3).
          05 G2 PIC 99.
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
<<             MSG.
           RECEIVE CIN MESSAGE INTO GRP.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
