      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c24-reserve-missing-integer
      *> rules: [FMT-12.4.5.14.2]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.14.2 format — RESERVE with integer-1 omitted
      *> General format: RESERVE integer-1 [AREA|AREAS]; integer-1 is
      *> not bracketed, so it is required. "RESERVE AREAS" is not a
      *> RESERVE clause.
      *>   cite.py --check 12.4.5.14.2 "integer-1"
      *>     -> OK §2023:12.4.5.14.2 (General format)
      *> The SELECT entry is otherwise valid; a general-format (pure
      *> syntax) violation is reported as a parse error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C24G.DAT"
               RESERVE AREAS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: l1c24_reserve_clause_forms
      *> rules: [FMT-12.4.5.14.2, 1985-FMT-VII.2.9.2, 1985-GR-VIII.2.3.4-5, 1985-GR-IX.2.3.4-6]
      *> accept: [85]
      *>---
      *> ISO §2023:12.4.5.14.2 format — RESERVE integer-1 [AREA | AREAS]
      *> General format: RESERVE integer-1 [AREA|AREAS]; RESERVE is the
      *> required word, AREA/AREAS a bracketed optional one-of.
      *>   cite.py --check 12.4.5.14.2 "integer-1"
      *>     -> OK §2023:12.4.5.14.2 (General format)
      *>   cite.py --check 5.5 "shall be unsigned and nonzero unless
      *>   otherwise specified in the associated rules"
      *>     -> OK §2023:5.5 SR1 (Integer operands)
      *> Each of the three spellings the format admits is written on
      *> its own file: RESERVE 5 AREAS (F1), RESERVE 1 AREA (F2),
      *> RESERVE 3 with the optional word omitted (F3). The number of
      *> areas is implementor latitude with no observable effect, so the
      *> golden pins that every spelling is ACCEPTED and the file it
      *> describes works: each file is written with one record and read
      *> back, so the expected output is the three records' contents
      *> F1-REC / F2-REC / F3-REC, then END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C24F1.DAT"
               ORGANIZATION IS SEQUENTIAL
               RESERVE 5 AREAS.
           SELECT F2 ASSIGN TO "L1C24F2.DAT"
               RESERVE 1 AREA
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "L1C24F3.DAT"
               RESERVE 3.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(6).
       FD F2.
       01 R2 PIC X(6).
       FD F3.
       01 R3 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3.
           MOVE "F1-REC" TO R1.
           WRITE R1.
           MOVE "F2-REC" TO R2.
           WRITE R2.
           MOVE "F3-REC" TO R3.
           WRITE R3.
           CLOSE F1 F2 F3.
           OPEN INPUT F1 F2 F3.
           MOVE SPACES TO R1 R2 R3.
           READ F1 AT END DISPLAY "F1-EOF".
           READ F2 AT END DISPLAY "F2-EOF".
           READ F3 AT END DISPLAY "F3-EOF".
           DISPLAY R1.
           DISPLAY R2.
           DISPLAY R3.
           CLOSE F1 F2 F3.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM L1C24F.
      *>--- test
      *> id: pb643-reserve-beyond-limit
      *> rules: [GR-12.4.5.14.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB643 - RESERVE integer-1 above this implementation's
      *> limit of 524,287 input-output areas is refused (COBOL2897).
      *>   cite.py --check 12.4.5.14.3 "If the RESERVE clause is
      *>     specified, the number of input-output areas allocated is
      *>     equal to the value of integer-1" -> OK §2023:12.4.5.14.3 GR1
      *>   cite.py --check 4.2.15 "A conforming implementation may
      *>     place such limits" -> OK §2023:4.2.15
      *> A connector's areas are ONE buffer of 4,096 bytes per area
      *> whose length is a 32-bit count, so 524,288 areas cannot be
      *> allocated, and GR1 makes the count exact: refused, never
      *> silently reduced (docs/CONFORMANCE.md DOC-A.1-164).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB643LIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb643lim.dat"
               ORGANIZATION IS SEQUENTIAL
               RESERVE 524288 AREAS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       PROCEDURE DIVISION.
           OPEN OUTPUT F.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb643_reserve_areas_all_organizations
      *> rules: [GR-12.4.5.14.3-1, 1985-GR-VII.2.9.3-1, 1985-GR-IX.2.3.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB643 - RESERVE integer-1 AREAS on every organization:
      *> the areas are allocated (sequential: the connector's reader and
      *> writer; relative and indexed: the store handle) and the records
      *> pass through them unchanged.
      *>
      *> "If the RESERVE clause is specified, the number of
      *> input-output areas allocated is equal to the value of
      *> integer-1."
      *>   cite.py: OK  §2023:12.4.5.14.3 GR1  (General rule)
      *> "The RESERVE clause allows the user to specify the number of
      *> input-output areas allocated."
      *>   cite.py: OK  §2023:12.4.5.14.1  (General)
      *> The clause names a COUNT of areas and nothing else, so it
      *> changes no record a program writes or reads.
      *>
      *> DERIVATION. With an input-output area of 4,096 bytes
      *> (docs/CONFORMANCE.md DOC-A.1-164):
      *>   SEQ (RESERVE 3 AREAS = 12,288 bytes): 300 records of 50
      *>     bytes (15,000 bytes) overflow the areas once before the
      *>     CLOSE; read back -> 300 records, first 1, last 300.
      *>   REL (RESERVE 2 AREAS): relative records 1 through 9; a
      *>     random READ of key 7 -> 7.
      *>   IDX (RESERVE 1 AREA): keys K01 through K09; a random READ
      *>     of K04 -> 4.
      *>   RPT, a report file (RESERVE 2 AREAS): 300 GENERATEs of a
      *>     one-line detail "ABC"; read back one byte at a time by
      *>     a second SELECT (CHK-F) -> 300 "A" bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB643ORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO "pb643seq.dat"
               ORGANIZATION IS SEQUENTIAL
               RESERVE 3 AREAS
               FILE STATUS IS S-ST.
           SELECT REL-F ASSIGN TO "pb643rel.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY
               RESERVE 2 AREAS
               FILE STATUS IS R-ST.
           SELECT IDX-F ASSIGN TO "pb643idx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY
               RESERVE 1 AREA
               FILE STATUS IS X-ST.
           SELECT RPT-F ASSIGN TO "pb643rpt.txt"
               RESERVE 2 AREAS.
           SELECT CHK-F ASSIGN TO "pb643rpt.txt"
               FILE STATUS IS C-ST.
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
       FD CHK-F.
       01 CHK-REC  PIC X.
       WORKING-STORAGE SECTION.
       01 C-ST     PIC XX.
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
           MOVE 0 TO N
           OPEN INPUT CHK-F
           PERFORM UNTIL C-ST NOT = "00"
               READ CHK-F AT END CONTINUE END-READ
               IF C-ST = "00" AND CHK-REC = "A"
                   ADD 1 TO N
               END-IF
           END-PERFORM
           CLOSE CHK-F
           MOVE N TO N-E
           DISPLAY "RPT " N-E
           EXIT PROGRAM.
       END PROGRAM PB643ORG.
