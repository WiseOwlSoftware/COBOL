      *>--- conformance-case
      *> id: GR-12_4_5_7_4-2
      *> rules: [GR-12.4.5.7.4-2, DOC-A.3-42]
      *> accept: {from: 2023}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.4 GR2 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REVSEQ FOR ALPHANUMERIC IS
               "C" "B" "A" "Z" "Y" "X".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               ALTERNATE RECORD KEY IS K2
               COLLATING SEQUENCE IS REVSEQ.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IREC.
           05 K1 PIC X.
           05 K2 PIC X.
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "A" TO K1 MOVE "Z" TO K2 WRITE IREC
           MOVE "B" TO K1 MOVE "Y" TO K2 WRITE IREC
           MOVE "C" TO K1 MOVE "X" TO K2 WRITE IREC
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ IDXF NEXT RECORD
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "P" K1 K2
               END-READ
           END-PERFORM
           MOVE "Z" TO K2
           START IDXF KEY IS NOT LESS THAN K2
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ IDXF NEXT RECORD
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "A" K1 K2
               END-READ
           END-PERFORM
           CLOSE IDXF
           STOP RUN.
