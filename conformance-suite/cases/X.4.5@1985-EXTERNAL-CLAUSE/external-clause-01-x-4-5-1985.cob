      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_4_5_2
      *> rules: [1985-FMT-X.4.5.2]
      *> accept: [85]
      *>---
      *> §1985:X.4.5.2 (THE EXTERNAL CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-ITEM IS EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
       P1.
           MOVE "HELLO" TO SHARED-ITEM.
           CALL "SUBPROG".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SHARED-ITEM IS EXTERNAL PIC X(5).
       PROCEDURE DIVISION.
       P2.
           DISPLAY SHARED-ITEM.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
      *>--- test
      *> id: g85_bf31_05
      *> rules: [1985-GR-X.4.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.4.5.4 GR1 - the external record "may be accessed and
      *> processed by any program in the run unit which describes and,
      *> optionally, redefines it". MAIN describes BF31-EXT as CODE
      *> X(2) + QTY 9(4) and stores AB/1234. R describes it as X(6) and
      *> REDEFINES it completely (GR2 permits a non-identical complete
      *> redefinition) as X(3)+X(3): R must see "AB1" and "234", and
      *> its MOVE "XY9" to the first half makes the record XY9234,
      *> which MAIN sees as "XY 9234". P describes it like MAIN, sees
      *> "XY 9234", ADDs 5 and MOVEs PQ: MAIN sees "PQ 9239". Each line
      *> fails if any program holds a private copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3105.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-EXT EXTERNAL.
           05  BF31-E-CODE PIC X(2).
           05  BF31-E-QTY  PIC 9(4).
       01  BF31-E-QTY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO BF31-E-CODE.
           MOVE 1234 TO BF31-E-QTY.
           CALL "G85BF3105R".
           MOVE BF31-E-QTY TO BF31-E-QTY-E
           DISPLAY "MAIN " BF31-E-CODE " " BF31-E-QTY-E.
           CALL "G85BF3105P".
           MOVE BF31-E-QTY TO BF31-E-QTY-E
           DISPLAY "MAIN " BF31-E-CODE " " BF31-E-QTY-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3105R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-EXT EXTERNAL PIC X(6).
       01  BF31-ALT REDEFINES BF31-EXT.
           05  BF31-ALT-1 PIC X(3).
           05  BF31-ALT-2 PIC X(3).
       PROCEDURE DIVISION.
       R-PARA.
           DISPLAY "R " BF31-ALT-1 " " BF31-ALT-2.
           MOVE "XY9" TO BF31-ALT-1.
           EXIT PROGRAM.
       END PROGRAM G85BF3105R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3105P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-EXT EXTERNAL.
           05  BF31-P-CODE PIC X(2).
           05  BF31-P-QTY  PIC 9(4).
       01  BF31-P-QTY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P-PARA.
           MOVE BF31-P-QTY TO BF31-P-QTY-E
           DISPLAY "P " BF31-P-CODE " " BF31-P-QTY-E.
           ADD 5 TO BF31-P-QTY.
           MOVE "PQ" TO BF31-P-CODE.
           EXIT PROGRAM.
       END PROGRAM G85BF3105P.
       END PROGRAM G85BF3105.
