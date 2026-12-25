      *>--- conformance-case
      *> id: 2002-GR-12_3_4_5_3-4
      *> rules: [2002-GR-12.3.4.5.3-4, 2014-GR-12.4.4.5.3-4,
      *>    2002-GR-14.8.47.3-37]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.5.3 GR4 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: GR4: DUPLICATES lets AK1 repeat, and without it AK2
      *> shall not repeat (status 22). But DISPLAY CNT shows an unedited
      *> numeric item, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "ALTKF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS AK2
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IXREC.
           05 PK  PIC X(3).
           05 AK1 PIC X(3).
           05 AK2 PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS  PIC XX.
       01  CNT PIC 9 VALUE 0.
       01  CNT-X PIC X VALUE SPACE.
       01  EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "001" TO PK MOVE "AAA" TO AK1 MOVE "X01" TO AK2
           WRITE IXREC
           DISPLAY "W1 " FS(1:1)
           MOVE "002" TO PK MOVE "AAA" TO AK1 MOVE "X02" TO AK2
           WRITE IXREC
           DISPLAY "W2 " FS(1:1)
           MOVE "003" TO PK MOVE "BBB" TO AK1 MOVE "X01" TO AK2
           WRITE IXREC
           DISPLAY "W3 " FS
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "AAA" TO AK1
           START IXF KEY IS EQUAL TO AK1
               INVALID KEY MOVE "Y" TO EOF
           END-START
           PERFORM UNTIL EOF = "Y"
               READ IXF NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END
                       IF AK1 = "AAA"
                           ADD 1 TO CNT
                       END-IF
               END-READ
           END-PERFORM
           MOVE CNT TO CNT-X
           DISPLAY "COUNT " CNT-X
           CLOSE IXF
           STOP RUN.
