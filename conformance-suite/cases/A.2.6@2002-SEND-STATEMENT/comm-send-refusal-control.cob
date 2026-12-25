      *>--- conformance-case
      *> id: comm-send-refusal-control
      *> rules: [2002-SR-A.2.6.2-1, 2002-SR-A.2.6.2-2,
      *>     2002-SR-A.2.6.2-3, 2002-SR-A.2.6.2-4, 2002-SR-A.2.6.2-7]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of the refused SEND operands of §2002:A.2.6.2.
      *> The last SEND names a group item: "an alphanumeric group item
      *> has class and category alphanumeric" (§2002:8.5.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4SNOK.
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
           SEND
               COUT FROM MSG WITH EMI.
           SEND COUT FROM
               MSG WITH EMI.
           SEND COUT FROM MSG
<<             WITH K1.
           SEND COUT FROM MSG WITH EMI AFTER ADVANCING
               LN LINES.
           SEND COUT FROM
               FUNCTION UPPER-CASE (MSG) WITH EMI.
           SEND COUT FROM GRP WITH EMI.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
