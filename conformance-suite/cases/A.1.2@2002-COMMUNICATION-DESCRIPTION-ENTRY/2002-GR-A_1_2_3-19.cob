      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-19
      *> rules: [2002-GR-A.1.2.3-19]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.3 GR19 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR19: during a SEND the MCS interprets
      *> data-name-2 as the number of leftmost positions of the SEND
      *> identifier to transfer; the test runs no SEND; what the text
      *> leaves to the implementor, which this test does not show: GR20:
      *> each data-name-5 holds 'a symbolic destination name previously
      *> known to the MCS'. Which names exist and what a SEND transfers
      *> are the MCS's and implementation's; the Annex A facility may be
      *> omitted; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEXT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10) VALUE "HELLOWORLD".
       01 ED-LEN PIC Z(3)9.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-COUNT
           MOVE 5 TO OUT-LEN
           MOVE OUT-LEN TO ED-LEN
           DISPLAY ED-LEN
           DISPLAY MSG (1:OUT-LEN)
           STOP RUN.
