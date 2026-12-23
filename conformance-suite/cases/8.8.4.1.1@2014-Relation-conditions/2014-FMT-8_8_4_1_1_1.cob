      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_1_1_1
      *> rules: [2014-FMT-8.8.4.1.1.1, 2014-GR-8.8.4.1.1-p2,
      *>    2014-GR-8.8.4.1.1.12-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.1.1 (Relation conditions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       CLASS-ID. RNEK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS RNEK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RNEK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BA PIC 1(4) VALUE B"1010".
       01 BB PIC 1(4) VALUE B"0101".
       01 BC PIC 1(4) VALUE B"1010".
       01 X PIC 9 VALUE 5.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       01 P3 USAGE POINTER.
       01 O1 USAGE OBJECT REFERENCE RNEK.
       01 O2 USAGE OBJECT REFERENCE RNEK.
       01 O3 USAGE OBJECT REFERENCE RNEK.
       01 T.
          05 TE PIC X OCCURS 5 INDEXED BY I1 I2.
       PROCEDURE DIVISION.
       P-1.
           IF BA <> BB DISPLAY "B1 T" ELSE DISPLAY "B1 F".
           IF BA IS <> BC DISPLAY "B2 T" ELSE DISPLAY "B2 F".
           SET P1 TO ADDRESS OF X.
           SET P2 TO NULL.
           SET P3 TO P1.
           IF P1 <> P2 DISPLAY "P1 T" ELSE DISPLAY "P1 F".
           IF P1 IS <> P3 DISPLAY "P2 T" ELSE DISPLAY "P2 F".
           INVOKE RNEK "NEW" RETURNING O1.
           INVOKE RNEK "NEW" RETURNING O2.
           SET O3 TO O1.
           IF O1 <> O2 DISPLAY "O1 T" ELSE DISPLAY "O1 F".
           IF O1 IS <> O3 DISPLAY "O2 T" ELSE DISPLAY "O2 F".
           SET I1 TO 3. SET I2 TO 4.
           IF I1 <> I2 DISPLAY "I1 T" ELSE DISPLAY "I1 F".
           IF I1 IS <> 3 DISPLAY "I2 T" ELSE DISPLAY "I2 F".
           STOP RUN.
       END PROGRAM RNE.
