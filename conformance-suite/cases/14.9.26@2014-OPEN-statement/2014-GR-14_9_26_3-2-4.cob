      *>--- conformance-case
      *> id: 2014-GR-14_9_26_3-2-4
      *> rules: [2014-GR-14.9.26.3-2, 2014-GR-9.1.14-p5,
      *>    2002-GR-14.8.26.3-2]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR2 (OPEN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R056MG.
      *> 2014:14.9.26.3 GR2, Table 20: a file open through the
      *> implicit OPEN of a MERGE is currently open. F1 is opened
      *> INPUT SHARING WITH READ ONLY (14.9.23.3), so in the output
      *> procedure another connector may open it only for INPUT,
      *> SHARING WITH ALL OTHER or READ ONLY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "r056mg1.dat"
               SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "r056mg2.dat" FILE STATUS IS S2.
           SELECT FB ASSIGN TO "r056mg1.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SB.
           SELECT W ASSIGN TO "r056mgw.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD FB.
       01 RB PIC X(4).
       SD W.
       01 WR.
          05 WK PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 SB PIC XX.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           WRITE R1 FROM "AAAA".
           WRITE R2 FROM "BBBB".
           CLOSE F1 F2.
           MERGE W ON ASCENDING KEY WK USING F1 F2
               OUTPUT PROCEDURE IS OUT-P.
           OPEN I-O SHARING WITH NO OTHER FB.
           DISPLAY "AFTER " SB.
           CLOSE FB.
           STOP RUN.
       OUT-P.
           OPEN I-O SHARING WITH ALL OTHER FB.
           DISPLAY "I-O ALL " SB.
           OPEN OUTPUT SHARING WITH ALL OTHER FB.
           DISPLAY "OUTPUT ALL " SB.
           OPEN INPUT SHARING WITH NO OTHER FB.
           DISPLAY "INPUT NO " SB.
           OPEN INPUT SHARING WITH ALL OTHER FB.
           DISPLAY "INPUT ALL " SB.
           CLOSE FB.
           PERFORM UNTIL E = "Y"
               RETURN W AT END MOVE "Y" TO E
                   NOT AT END DISPLAY "REC " WK
               END-RETURN
           END-PERFORM.
