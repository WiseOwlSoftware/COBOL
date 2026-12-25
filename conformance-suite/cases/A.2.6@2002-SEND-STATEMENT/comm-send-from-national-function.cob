      *>--- conformance-case
      *> id: comm-send-from-national-function
      *> rules: [2002-SR-A.2.6.2-7]
      *> flag: {kind: syntax, at: [2002]}
      *> control: comm-send-refusal-control-function
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR7: "If identifier-1 is a function-identifier,
      *> it shall reference an alphanumeric function." The marked line
      *> breaks it: a national function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10) VALUE "HELLO".
       01 NI PIC 9(3) VALUE 1.
       01 NA PIC N(5) VALUE N"HELLO".
       01 BO PIC 1(8) VALUE B"1".
       01 IX USAGE INDEX.
       01 K1 PIC 9 VALUE 1.
       01 KS PIC S9 VALUE 1.
       01 K2 PIC 99 VALUE 1.
       01 KV PIC V9 VALUE 0.1.
       01 KX PIC X VALUE "1".
       01 LN PIC 9 VALUE 1.
       01 LV PIC 9V9 VALUE 1.5.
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
           SEND
               COUT FROM MSG WITH EMI.
           SEND COUT FROM
               MSG WITH EMI.
           SEND COUT FROM MSG
               WITH K1.
           SEND COUT FROM MSG WITH EMI AFTER ADVANCING
               LN LINES.
           SEND COUT FROM
<<             FUNCTION NATIONAL-OF (MSG) WITH EMI.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
