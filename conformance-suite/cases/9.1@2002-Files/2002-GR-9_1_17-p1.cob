      *>--- conformance-case
      *> id: 2002-GR-9_1_17-p1
      *> rules: [2002-GR-9.1.17-p1, 2014-GR-9.1.17-p1,
      *>    2014-SR-9.1.17-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.17 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "MRGF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "MRGF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SF ASSIGN TO "MRGSF.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       SD SF.
       01 SR.
          05 SK PIC X(3).
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A01" TO R1
           WRITE R1
           MOVE "C03" TO R1
           WRITE R1
           CLOSE F1
           OPEN OUTPUT F2
           MOVE "B02" TO R2
           WRITE R2
           MOVE "D04" TO R2
           WRITE R2
           CLOSE F2
           MERGE SF ON ASCENDING KEY SK
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       OUT-PROC.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY SK
               END-RETURN
           END-PERFORM.
