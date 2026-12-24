      *>--- conformance-case
      *> id: 2014-GR-14_6_6-5
      *> rules: [2014-GR-14.6.6-5, 2014-GR-8.1.4-p2]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.6 GR5 (Execution). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.6.6-5: MERGE uses the locale of its alphabet
      *> and a switch during it has no effect
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           ALPHABET SPA IS LOCALE ES
           LOCALE ES IS "es-ES".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgl1.dat".
           SELECT F2 ASSIGN TO "mrgl2.dat".
           SELECT MF ASSIGN TO "mrgl3.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(2).
       FD F2.
       01 R2 PIC X(2).
       SD MF.
       01 MR PIC X(2).
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X(2) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       M1.
           OPEN OUTPUT F1 F2
           MOVE "na" TO R1 WRITE R1
           MOVE "ñu" TO R1 WRITE R1
           MOVE "nz" TO R2 WRITE R2
           CLOSE F1 F2
           DISPLAY "MERGE CURRENT, SWITCH IN OUTPUT"
           MERGE MF ON ASCENDING KEY MR
               COLLATING SEQUENCE IS CUR
               USING F1 F2
               OUTPUT PROCEDURE IS SWITCHER
           OPEN OUTPUT F1 F2
           MOVE "na" TO R1 WRITE R1
           MOVE "nz" TO R1 WRITE R1
           MOVE "ñu" TO R2 WRITE R2
           CLOSE F1 F2
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           DISPLAY "MERGE NAMED"
           MERGE MF ON ASCENDING KEY MR
               COLLATING SEQUENCE IS SPA
               USING F1 F2
               OUTPUT PROCEDURE IS DRAIN
           MOVE "ñu" TO E(1)
           MOVE "nz" TO E(2)
           MOVE "na" TO E(3)
           SORT E ASCENDING COLLATING SEQUENCE IS SPA
           IF E(3) = "ñu" DISPLAY "TABLE " E(1) " " E(2) " n-tilde-u"
           ELSE DISPLAY "TABLE NOT IN SPANISH ORDER" END-IF
           STOP RUN.
       SWITCHER SECTION.
       S1.
           RETURN MF AT END GO TO S9 END-RETURN
           IF MR = "ñu" DISPLAY "n-tilde-u" ELSE DISPLAY MR END-IF
           SET LOCALE LC_COLLATE TO ES
           GO TO S1.
       S9.
           EXIT.
       DRAIN SECTION.
       D1P.
           RETURN MF AT END GO TO D9 END-RETURN
           IF MR = "ñu" DISPLAY "n-tilde-u" ELSE DISPLAY MR END-IF
           GO TO D1P.
       D9.
           EXIT.
