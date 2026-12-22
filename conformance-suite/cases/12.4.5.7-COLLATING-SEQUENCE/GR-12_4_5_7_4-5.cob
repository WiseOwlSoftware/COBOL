      *>--- conformance-case
      *> id: GR-12_4_5_7_4-5
      *> rules: [GR-12.4.5.7.4-5, 2014-GR-12.4.4.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.4 GR5 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text,
      *> §2023:12.4.5.7.4 GR5) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NKEYSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS REVN.
       SPECIAL-NAMES.
           ALPHABET REVN FOR NATIONAL IS N"C" N"B" N"A"
           ALPHABET NATN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "NKEYSEQ.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS NF-KEY
               FILE STATUS IS WS-FS.
           SELECT SF ASSIGN TO "NKEYSRT".
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NF-REC.
           05 NF-KEY  PIC N(1).
           05 NF-DATA PIC X(1).
       SD  SF.
       01  SR.
           05 SR-KEY  PIC N(1).
           05 SR-DATA PIC X(1).
       WORKING-STORAGE SECTION.
       01  WS-FS  PIC XX.
       01  FILE-ORDER PIC X(3) VALUE SPACES.
       01  SORT-ORDER PIC X(3) VALUE SPACES.
       01  P PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT NF
           MOVE N"C" TO NF-KEY
           MOVE "3" TO NF-DATA
           WRITE NF-REC
           MOVE N"A" TO NF-KEY
           MOVE "1" TO NF-DATA
           WRITE NF-REC
           MOVE N"B" TO NF-KEY
           MOVE "2" TO NF-DATA
           WRITE NF-REC
           CLOSE NF
           OPEN INPUT NF
           MOVE 1 TO P
           PERFORM 3 TIMES
               READ NF NEXT RECORD
                   AT END
                       CONTINUE
                   NOT AT END
                       MOVE NF-DATA TO FILE-ORDER (P:1)
                       ADD 1 TO P
               END-READ
           END-PERFORM
           CLOSE NF
           SORT SF ON ASCENDING KEY SR-KEY
               COLLATING SEQUENCE FOR NATIONAL IS NATN
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT
           IF FILE-ORDER = SORT-ORDER
               DISPLAY "NATIONAL KEY NATIVE"
           ELSE
               DISPLAY "NATIONAL KEY OTHER"
           END-IF
           STOP RUN.
       P-IN.
           MOVE N"C" TO SR-KEY
           MOVE "3" TO SR-DATA
           RELEASE SR
           MOVE N"A" TO SR-KEY
           MOVE "1" TO SR-DATA
           RELEASE SR
           MOVE N"B" TO SR-KEY
           MOVE "2" TO SR-DATA
           RELEASE SR.
       P-OUT.
           MOVE 1 TO P
           PERFORM 3 TIMES
               RETURN SF
                   AT END
                       CONTINUE
                   NOT AT END
                       MOVE SR-DATA TO SORT-ORDER (P:1)
                       ADD 1 TO P
               END-RETURN
           END-PERFORM.
