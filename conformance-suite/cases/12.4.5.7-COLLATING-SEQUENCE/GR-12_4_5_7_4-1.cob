      *>--- conformance-case
      *> id: GR-12_4_5_7_4-1
      *> rules: [GR-12.4.5.7.4-1, GR-8.1.4-p1, 2014-GR-14.9.29.3-19,
      *>    2014-FMT-12.4.4.1, 2002-GR-14.8.29.3-18, GR-14.9.30.4-21]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.4 GR1 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:12.4.5.7.4
      *> GR1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LETFIRST IS "A" THRU "Z".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "CSEQIX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE IS LETFIRST.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X.
           05 IX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "1" TO IX-KEY
           MOVE "DIGT" TO IX-DATA
           WRITE IX-REC
           MOVE "A" TO IX-KEY
           MOVE "LETR" TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           PERFORM UNTIL WS-EOF = "Y"
               READ IXF NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY IX-KEY " " IX-DATA
               END-READ
           END-PERFORM
           CLOSE IXF
           STOP RUN.
