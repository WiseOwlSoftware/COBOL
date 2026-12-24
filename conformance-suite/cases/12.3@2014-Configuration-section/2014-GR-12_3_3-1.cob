      *>--- conformance-case
      *> id: 2014-GR-12_3_3-1
      *> rules: [2014-GR-12.3.3-1, 2014-GR-12.3.5.3-1]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.3 GR1; §2014:12.3.5.3 GR1 (Configuration section).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS TR
           PROGRAM COLLATING SEQUENCE IS REV NREV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A"
           ALPHABET NREV FOR NATIONAL IS N"B" N"A"
           CLASS VOWEL IS "A" "E"
           CURRENCY SIGN IS "#"
           DECIMAL-POINT IS COMMA
           LOCALE TR IS "tr-TR"
           CONSOLE IS OUTDEV
           SYMBOLIC CHARACTERS STAR IS 43.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       PROCEDURE DIVISION.
           CALL "S19NMID"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NMID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X VALUE "A".
       01 NA PIC N VALUE N"A".
       01 ED PIC ##.##9,99.
       01 U PIC X.
       PROCEDURE DIVISION.
           IF XA > "B" DISPLAY "MID PCS=REV"
               ELSE DISPLAY "MID PCS=NATIVE" END-IF
           IF NA > N"B" DISPLAY "MID NPCS=REV"
               ELSE DISPLAY "MID NPCS=NATIVE" END-IF
           MOVE UPPER-CASE("i") TO U
           IF U = "I" DISPLAY "MID CC=CODED SET"
               ELSE DISPLAY "MID CC=TR" END-IF
           IF XA IS VOWEL DISPLAY "MID CLS=YES"
               ELSE DISPLAY "MID CLS=NO" END-IF
           MOVE 1234,5 TO ED
           DISPLAY "MID CUR=" ED
           MOVE STAR TO U
           IF U = X"2A" DISPLAY "MID SYM=YES"
               ELSE DISPLAY "MID SYM=NO" END-IF
           DISPLAY "MID MNE" UPON OUTDEV
           DISPLAY "MID INT=" REVERSE("cba")
           CALL "S19NLEA"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NLEA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X VALUE "A".
       01 NA PIC N VALUE N"A".
       01 ED PIC ##.##9,99.
       01 U PIC X.
       PROCEDURE DIVISION.
           IF XA > "B" DISPLAY "LEAF PCS=REV"
               ELSE DISPLAY "LEAF PCS=NATIVE" END-IF
           IF NA > N"B" DISPLAY "LEAF NPCS=REV"
               ELSE DISPLAY "LEAF NPCS=NATIVE" END-IF
           MOVE UPPER-CASE("i") TO U
           IF U = "I" DISPLAY "LEAF CC=CODED SET"
               ELSE DISPLAY "LEAF CC=TR" END-IF
           IF XA IS VOWEL DISPLAY "LEAF CLS=YES"
               ELSE DISPLAY "LEAF CLS=NO" END-IF
           MOVE 1234,5 TO ED
           DISPLAY "LEAF CUR=" ED
           MOVE STAR TO U
           IF U = X"2A" DISPLAY "LEAF SYM=YES"
               ELSE DISPLAY "LEAF SYM=NO" END-IF
           DISPLAY "LEAF MNE" UPON OUTDEV
           DISPLAY "LEAF INT=" REVERSE("cba")
           GOBACK.
       END PROGRAM S19NLEA.
       END PROGRAM S19NMID.
       END PROGRAM S19NOUT.
