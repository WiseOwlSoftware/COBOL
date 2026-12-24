      *>--- conformance-case
      *> id: 2002-SR-13_16_59_2-2
      *> rules: [2002-SR-13.16.59.2-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.59.2 SR2: "The category of the data item
      *> referenced by identifier-1 shall be a permissible category as
      *> a sending operand in a MOVE statement where the receiving
      *> operand has the same PICTURE clause as the subject of the
      *> entry." The legal side: an integer item is used by a
      *> numeric-edited screen item, as MOVE allows. The test
      *> 2002-SR-13_16_59_2-2-2 holds the refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USINGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) VALUE 1234.
       01 WS-ED  PIC Z,ZZ9.
       SCREEN SECTION.
       01 SCR.
          05 SCR-F LINE 1 COLUMN 1 PIC Z,ZZ9 USING WS-NUM.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           DISPLAY 'USING ACCEPTED'
           STOP RUN.
