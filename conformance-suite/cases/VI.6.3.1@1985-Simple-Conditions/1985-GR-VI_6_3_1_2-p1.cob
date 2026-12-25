      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_1_2-p1
      *> rules: [1985-GR-VI.6.3.1.2-p1, 1985-GR-VI.6.3.1.2-p4, 1985-GR-VI.6.3.1.2-p5, 1985-SR-VI.6.3.1.2-p3,
      *>    1985-GR-VI.6.3.1.2-3, 1985-GR-VI.6.3.1.2-4,
      *>    1985-GR-VI.6.3.1.2-p7, 1985-GR-VI.6.3.1.2-p8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6904: portable. Leg C6 copied the character bytes of the
      *> signed item S3 (-123) into the unsigned U3 through two alphanumeric
      *> REDEFINES and tested U3 NUMERIC. What those bytes hold for the
      *> sign is the implementor's: "the implementor defines what
      *> constitutes valid sign(s) for data items not described with the
      *> SIGN IS SEPARATE clause" (§1985:VI.6.3.1.2 p5), so no portable
      *> program observes C6 and the leg, with S3X and U3X, is removed. C5
      *> stays: S3 is written only by the MOVE and tested NUMERIC, whose
      *> result is T for a valid sign the MOVE put there. Legs H2 and H3
      *> (review R1-4) tested "09AG" against HEXD, whose THRU phrases
      *> name "the contiguous characters in the native character set"
      *> (§1985:VI.4.5.4 GR10): whether G lies inside 0-9 or A-F is the
      *> native set's, "The implementor-defined character set"
      *> (§1985:III.2 p179). They now test HEXL, whose literal lists its
      *> characters ("each character in the literal is included in the
      *> set of characters identified by class-name-1", GR10), so G is
      *> outside it under every native set. H1 reads only HEXD's ends.
      *> CC, A3 and H4: NOT and the next key word are one class test
      *> (p4), false for an operand that is numeric, alphabetic, of the
      *> class. Fails if every test with NOT is true.
      *> D1 and D2: the usage of XD is explicitly DISPLAY, that of the
      *> others implicitly. Fails if an item with a USAGE clause is
      *> refused or misread.
      *> §1985:VI.6.3.1.2 p1; §1985:VI.6.3.1.2 p4; §1985:VI.6.3.1.2 p5;
      *> §1985:VI.6.3.1.2 p3 (Simple Conditions). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-10.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S10CLS.
      * 1985 VI.6.3.1.2: class condition results, NOT, signs,
      * zero-length group item.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9" "A" THRU "F"
           CLASS HEXL IS "0123456789ABCDEF".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X4       PIC X(4).
       01  U3       PIC 9(3).
       01  S3       PIC S9(3).
       01  SS       PIC S9(3) SIGN LEADING SEPARATE.
       01  SSX REDEFINES SS PIC X(4).
       01  ST       PIC S9(3) SIGN TRAILING SEPARATE.
       01  STX REDEFINES ST PIC X(4).
       01  AL       PIC A(4).
       01  N        PIC 9 VALUE 0.
       01  ZG.
           05  ZE   PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  XD       PIC X(3) USAGE IS DISPLAY VALUE "123".
       PROCEDURE DIVISION.
       P0.
           MOVE "1234" TO X4.
           IF X4 IS NUMERIC DISPLAY "C1 T" ELSE DISPLAY "C1 F".
           IF X4 IS NOT NUMERIC DISPLAY "CC T" ELSE DISPLAY "CC F".
           MOVE "12A4" TO X4.
           IF X4 IS NUMERIC DISPLAY "C2 T" ELSE DISPLAY "C2 F".
           IF X4 IS NOT NUMERIC DISPLAY "C3 T" ELSE DISPLAY "C3 F".
           MOVE 123 TO U3.
           IF U3 IS NUMERIC DISPLAY "C4 T" ELSE DISPLAY "C4 F".
           MOVE -123 TO S3.
           IF S3 IS NUMERIC DISPLAY "C5 T" ELSE DISPLAY "C5 F".
           MOVE "+123" TO SSX.
           IF SS IS NUMERIC DISPLAY "C7 T" ELSE DISPLAY "C7 F".
           MOVE "-123" TO SSX.
           IF SS IS NUMERIC DISPLAY "C8 T" ELSE DISPLAY "C8 F".
           MOVE " 123" TO SSX.
           IF SS IS NUMERIC DISPLAY "C9 T" ELSE DISPLAY "C9 F".
           MOVE "123*" TO STX.
           IF ST IS NUMERIC DISPLAY "CA T" ELSE DISPLAY "CA F".
           MOVE "123-" TO STX.
           IF ST IS NUMERIC DISPLAY "CB T" ELSE DISPLAY "CB F".
           MOVE "Ab z" TO AL.
           IF AL IS ALPHABETIC DISPLAY "A1 T" ELSE DISPLAY "A1 F".
           IF AL IS NOT ALPHABETIC DISPLAY "A3 T" ELSE DISPLAY "A3 F".
           MOVE "Ab1z" TO X4.
           IF X4 IS ALPHABETIC DISPLAY "A2 T" ELSE DISPLAY "A2 F".
           MOVE "ab z" TO X4.
           IF X4 IS ALPHABETIC-LOWER DISPLAY "L1 T"
               ELSE DISPLAY "L1 F".
           MOVE "aB z" TO X4.
           IF X4 IS ALPHABETIC-LOWER DISPLAY "L2 T"
               ELSE DISPLAY "L2 F".
           MOVE "AB Z" TO X4.
           IF X4 IS ALPHABETIC-UPPER DISPLAY "U1 T"
               ELSE DISPLAY "U1 F".
           MOVE "AbZ " TO X4.
           IF X4 IS ALPHABETIC-UPPER DISPLAY "U2 T"
               ELSE DISPLAY "U2 F".
           IF X4 IS NOT ALPHABETIC-UPPER DISPLAY "U3 T"
               ELSE DISPLAY "U3 F".
           MOVE "09AF" TO X4.
           IF X4 IS HEXD DISPLAY "H1 T" ELSE DISPLAY "H1 F".
           IF X4 IS NOT HEXL DISPLAY "H4 T" ELSE DISPLAY "H4 F".
           MOVE "09AG" TO X4.
           IF X4 IS HEXL DISPLAY "H2 T" ELSE DISPLAY "H2 F".
           IF X4 IS NOT HEXL DISPLAY "H3 T" ELSE DISPLAY "H3 F".
           MOVE 0 TO N.
           IF ZG IS NUMERIC DISPLAY "Z1 T" ELSE DISPLAY "Z1 F".
           IF ZG IS ALPHABETIC DISPLAY "Z2 T" ELSE DISPLAY "Z2 F".
           IF ZG IS NOT NUMERIC DISPLAY "Z3 T" ELSE DISPLAY "Z3 F".
           IF ZG IS NOT ALPHABETIC DISPLAY "Z4 T" ELSE DISPLAY "Z4 F".
           IF ZG IS HEXD DISPLAY "Z5 T" ELSE DISPLAY "Z5 F".
           IF ZG IS NOT HEXD DISPLAY "Z6 T" ELSE DISPLAY "Z6 F".
           IF XD IS NUMERIC DISPLAY "D1 T" ELSE DISPLAY "D1 F".
           IF XD IS ALPHABETIC DISPLAY "D2 T" ELSE DISPLAY "D2 F".
           STOP RUN.
