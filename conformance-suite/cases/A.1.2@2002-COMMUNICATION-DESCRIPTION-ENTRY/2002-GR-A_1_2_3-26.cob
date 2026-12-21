      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-26
      *> rules: [2002-GR-A.1.2.3-26]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR26 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR26: data-name-1 has the format 'YYMMDD'…
      *> updated only by the MCS as part of the execution of a RECEIVE
      *> statement. It is the I-O CD's MESSAGE DATE, which the test
      *> never declares; what the text leaves to the implementor, which
      *> this test does not show: The communication facility of Annex A
      *> is an optional element an implementation may omit. The date's
      *> content comes only from the MCS at RECEIVE. With no RECEIVE, a
      *> communication item without VALUE has an undefined initial
      *> value. Only the form and its 6-digit size are portable
      *> (undefined: §2002:B.2 item 20); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDMDATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N                PIC Z9.
       COMMUNICATION SECTION.
       CD  CD-IO FOR I-O
           MESSAGE DATE IS MDATE
           MESSAGE TIME IS MTIME
           SYMBOLIC TERMINAL IS STERM
           TEXT LENGTH IS TLEN
           END KEY IS EKEY
           STATUS KEY IS SKEY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (MDATE) TO N
           DISPLAY N
           STOP RUN.
