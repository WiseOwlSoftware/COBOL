      *>--- conformance-case
      *> id: 2002-GR-9_1_12_8-1-2
      *> rules: [2002-GR-9.1.12.8-1, 2014-GR-9.1.14-2,
      *>    2014-GR-9.1.12.8-1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-18, 2002-B.3-24, 2002-B.3-28, 2014-A.3-26, 2014-A.3-28, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.8 GR1 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 9.1.12.8 GR1 c and d isolated: holder/requester ALL OTHER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSHCD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FRO ASSIGN TO "PSHCD.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-RO.
           SELECT FIO ASSIGN TO "PSHCD.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS ST-IO.
       DATA DIVISION.
       FILE SECTION.
       FD  FRO.
       01  RO-REC PIC X(5).
       FD  FIO.
       01  IO-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST-RO PIC XX.
       01  ST-IO PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FIO
           MOVE "AAAAA" TO IO-REC
           WRITE IO-REC
           CLOSE FIO
           OPEN INPUT SHARING WITH READ ONLY FRO
           OPEN I-O SHARING WITH ALL OTHER FIO
           DISPLAY "C-IO " ST-IO
           IF ST-IO = "00" CLOSE FIO END-IF
           OPEN EXTEND SHARING WITH ALL OTHER FIO
           DISPLAY "C-EXT " ST-IO
           IF ST-IO = "00" CLOSE FIO END-IF
           CLOSE FRO
           OPEN I-O SHARING WITH ALL OTHER FIO
           DISPLAY "D-HOLD-IO " ST-IO
           OPEN INPUT SHARING WITH READ ONLY FRO
           DISPLAY "D-RO-VS-IO " ST-RO
           IF ST-RO = "00" CLOSE FRO END-IF
           CLOSE FIO
           OPEN EXTEND SHARING WITH ALL OTHER FIO
           OPEN INPUT SHARING WITH READ ONLY FRO
           DISPLAY "D-RO-VS-EXT " ST-RO
           IF ST-RO = "00" CLOSE FRO END-IF
           CLOSE FIO
           STOP RUN.
