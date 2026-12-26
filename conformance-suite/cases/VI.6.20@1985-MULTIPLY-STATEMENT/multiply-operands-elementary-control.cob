      *>--- conformance-case
      *> id: multiply-operands-elementary-control
      *> rules: [1985-SR-VI.6.20.3-1, 2002-SR-14.8.25.2-1,
      *>    2014-SR-14.9.25.2-1, SR-14.9.26.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of multiply-by-the-digits-of-a-group and of
      *> multiply-a-numeric-edited-item-giving: identifier-1 is the
      *> numeric item G1 of the group, and the numeric edited item
      *> follows GIVING. ED is 4, and then B is 16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYELC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1 PIC 99 VALUE 2.
       01  B PIC 99 VALUE 8.
       01  B-E PIC Z9.
       01  ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO ED.
           MULTIPLY G1 BY 2 GIVING ED.
           DISPLAY ED.
           MULTIPLY G1 BY B.
           MOVE B TO B-E.
           DISPLAY B-E.
           STOP RUN.
