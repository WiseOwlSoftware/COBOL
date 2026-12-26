      *>--- conformance-case
      *> id: imperative-communication-verbs-in-a-phrase-85
      *> rules: [1985-SR-IV.6.4.2.3.1-p1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.3.1 lists DISABLE, ENABLE, PURGE and SEND among
      *> the imperative verbs, so a statement of each may stand where a
      *> format has imperative-statement: here in the ON SIZE ERROR
      *> phrase of an ADD statement. The sum 1 fits in N, so the phrase
      *> is not executed and the program needs no message control
      *> system. A compiler that leaves a verb out of its imperative
      *> statements refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPCOMM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       01  N PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT SYMBOLIC QUEUE IS IN-Q STATUS KEY IS IST.
       CD  COUT FOR OUTPUT DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1
           STATUS KEY IS OS.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 TO N
               ON SIZE ERROR
                   ENABLE INPUT CIN
                   DISABLE INPUT CIN
                   SEND COUT FROM MSG WITH EMI
                   PURGE COUT
                   DISPLAY "SIZE ERROR"
           END-ADD.
           IF N = 1 DISPLAY "N IS 1".
           STOP RUN.
