      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-10
      *> rules: [2002-GR-13.16.38.3-10, 2014-GR-13.18.40.3-10]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR10 (§2014:13.18.40.3 GR10): a
      *> national-edited item has at least one symbol N and "at least
      *> one of the symbols from the set 'B', '0', '/'". WS-NE has the
      *> three together, the other items each one of them alone. Each
      *> character inserted stands at the place of its symbol. Fails if
      *> one of the three does not make the item national-edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NE PIC NNBNN/N0.
       01 WS-B PIC NNBNN.
       01 WS-0 PIC NN0NN.
       01 WS-S PIC N/N.
       PROCEDURE DIVISION.
           MOVE N"ABCDE" TO WS-NE
           IF WS-NE = N"AB CD/E0"
               DISPLAY "AB CD/E0"
           ELSE
               DISPLAY "NOT AB CD/E0"
           END-IF
           MOVE N"ABCD" TO WS-B WS-0
           MOVE N"AB" TO WS-S
           IF WS-B = N"AB CD"
               DISPLAY "AB CD"
           ELSE
               DISPLAY "NOT AB CD"
           END-IF
           IF WS-0 = N"AB0CD"
               DISPLAY "AB0CD"
           ELSE
               DISPLAY "NOT AB0CD"
           END-IF
           IF WS-S = N"A/B"
               DISPLAY "A/B"
           ELSE
               DISPLAY "NOT A/B"
           END-IF
           STOP RUN.
