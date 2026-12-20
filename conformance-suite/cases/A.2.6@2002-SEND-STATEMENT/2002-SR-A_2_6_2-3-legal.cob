      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-3-legal
      *> rules: [2002-SR-A.2.6.2-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR3 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> SR3: identifier-2 shall reference a one-character integer
      *> without an operational sign; END-IND PIC 9 is such an item and
      *> is named in WITH identifier-2; what the text leaves to the
      *> implementor, which this test does not show: SEND and the CD
      *> entry belong to the communication facility of Annex A, which an
      *> implementation may omit, so even acceptance of the form is not
      *> portable. The test also DISPLAYs END-IND, an unedited PIC 9
      *> item; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDSR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG       PIC X(10) VALUE "HELLO".
       01 END-IND   PIC 9 VALUE 3.
       01 GO-FLAG   PIC 9 VALUE 0.
       01 IND-ED    PIC Z.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE END-IND TO IND-ED
           DISPLAY "IND=" IND-ED
           IF GO-FLAG = 1
               MOVE 10 TO OUT-LEN
               SEND OUT-CD FROM MSG WITH END-IND
           END-IF
           MOVE 1 TO END-IND
           MOVE END-IND TO IND-ED
           DISPLAY "IND=" IND-ED
           STOP RUN.
