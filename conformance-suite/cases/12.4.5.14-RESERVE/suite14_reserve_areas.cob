      *>--- conformance-case
      *> id: suite14_reserve_areas
      *> rules: [GR-12.4.5.14.3-1, 1985-GR-VII.2.9.3-1,
      *>    1985-GR-IX.2.3.4-6, 1985-SR-VIII.2.3.3-3, 1985-SR-IX.2.3.3-3,
      *>    1985-SR-XIII.2.3.3-3, 2014-GR-12.4.4.13.2-1]
      *> accept: [85, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> The RESERVE clause names a number of input-output areas
      *> (§1985:VII.2.9.3, §2014:12.4.4.13.2 GR1, §2023:12.4.5.14.3 GR1).
      *> It changes no record that a program writes or reads: a
      *> sequential file gives back its 300 records in order, a relative
      *> file record 7 and an indexed file record K04.
      *> RPT-F is a report file with the clause; the form of a report
      *> file is the implementor's, so it is written and not read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RSVA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO "s14rsvseq.dat"
               ORGANIZATION IS SEQUENTIAL
               RESERVE 3 AREAS
               FILE STATUS IS S-ST.
           SELECT REL-F ASSIGN TO "s14rsvrel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY
               RESERVE 2 AREAS
               FILE STATUS IS R-ST.
           SELECT IDX-F ASSIGN TO "s14rsvidx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY
               RESERVE 1 AREA
               FILE STATUS IS X-ST.
           SELECT RPT-F ASSIGN TO "s14rsvrpt.txt"
               RESERVE 2 AREAS.
       DATA DIVISION.
       FILE SECTION.
       FD SEQ-F.
       01 SEQ-REC.
          05 SEQ-NO   PIC 9(3).
          05 SEQ-FILL PIC X(47).
       FD REL-F.
       01 REL-REC.
          05 REL-NO   PIC 9(3).
          05 REL-FILL PIC X(17).
       FD IDX-F.
       01 IDX-REC.
          05 IDX-KEY  PIC X(3).
          05 IDX-NO   PIC 9(3).
       FD RPT-F REPORT IS R-P.
       WORKING-STORAGE SECTION.
       01 S-ST     PIC XX.
       01 R-ST     PIC XX.
       01 X-ST     PIC XX.
       01 REL-KEY  PIC 9(4).
       01 I        PIC 9(3).
       01 N        PIC 9(3).
       01 FIRST-NO PIC 9(3).
       01 LAST-NO  PIC 9(3).
       01  N-E PIC ZZ9.
       01  FIRST-NO-E PIC ZZ9.
       01  LAST-NO-E PIC ZZ9.
       01  REL-NO-E PIC ZZ9.
       01  IDX-NO-E PIC ZZ9.
       REPORT SECTION.
       RD R-P.
       01 DET TYPE DE.
          02 LINE PLUS 1.
             03 COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-F
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 300
               MOVE I TO SEQ-NO
               MOVE ALL "S" TO SEQ-FILL
               WRITE SEQ-REC
           END-PERFORM
           CLOSE SEQ-F
           MOVE 0 TO N
           OPEN INPUT SEQ-F
           PERFORM UNTIL S-ST NOT = "00"
               READ SEQ-F AT END CONTINUE END-READ
               IF S-ST = "00"
                   ADD 1 TO N
                   IF N = 1
                       MOVE SEQ-NO TO FIRST-NO
                   END-IF
                   MOVE SEQ-NO TO LAST-NO
               END-IF
           END-PERFORM
           CLOSE SEQ-F
           MOVE N TO N-E
           MOVE FIRST-NO TO FIRST-NO-E
           MOVE LAST-NO TO LAST-NO-E
           DISPLAY "SEQ " N-E " FIRST " FIRST-NO-E " LAST " LAST-NO-E
           OPEN OUTPUT REL-F
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 9
               MOVE I TO REL-KEY
               MOVE I TO REL-NO
               MOVE ALL "R" TO REL-FILL
               WRITE REL-REC INVALID KEY CONTINUE END-WRITE
           END-PERFORM
           CLOSE REL-F
           OPEN INPUT REL-F
           MOVE 7 TO REL-KEY
           READ REL-F INVALID KEY CONTINUE END-READ
           MOVE REL-NO TO REL-NO-E
           DISPLAY "REL " R-ST " " REL-NO-E
           CLOSE REL-F
           OPEN OUTPUT IDX-F
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 9
               MOVE I TO IDX-NO
               MOVE "K0" TO IDX-KEY(1:2)
               MOVE IDX-NO(3:1) TO IDX-KEY(3:1)
               WRITE IDX-REC INVALID KEY CONTINUE END-WRITE
           END-PERFORM
           CLOSE IDX-F
           OPEN INPUT IDX-F
           MOVE "K04" TO IDX-KEY
           READ IDX-F INVALID KEY CONTINUE END-READ
           MOVE IDX-NO TO IDX-NO-E
           DISPLAY "IDX " X-ST " " IDX-NO-E
           CLOSE IDX-F
           OPEN OUTPUT RPT-F
           INITIATE R-P
           PERFORM 300 TIMES
               GENERATE DET
           END-PERFORM
           TERMINATE R-P
           CLOSE RPT-F
           DISPLAY "RPT WRITTEN"
           STOP RUN.
