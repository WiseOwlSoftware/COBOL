      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_3_3-p1
      *> rules: [1985-GR-IV.4.3.3-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.3 p1 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.3-p1: every elementary item has a class and a
      * category; a group is treated at object time as alphanumeric
      * regardless of the class of its subordinate items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NUM.
           05  GN1           PIC 9(2) VALUE 11.
           05  GN2           PIC 9(2) VALUE 22.
       01  E-ALPHA           PIC A(4) VALUE "ABCD".
       01  E-NUM             PIC 9(4) VALUE 12.
       01  E-NED             PIC Z(3)9.
       01  E-AED             PIC XXBX.
       01  E-AN              PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12 TO G-NUM.
           DISPLAY "G-NUM=[" G-NUM "]".
           MOVE E-NUM TO G-NUM.
           DISPLAY "G-NUM FROM NUM=[" G-NUM "]".
           IF E-ALPHA ALPHABETIC DISPLAY "ALPHABETIC OK".
           IF E-NUM NUMERIC DISPLAY "NUMERIC OK".
           MOVE E-NUM TO E-NED.
           DISPLAY "NED=[" E-NED "]".
           MOVE "ABC" TO E-AED.
           DISPLAY "AED=[" E-AED "]".
           MOVE E-NED TO E-AN.
           DISPLAY "AN=[" E-AN "]".
           EXIT PROGRAM.
       END PROGRAM GRPCLS.
      *>--- test
      *> id: 1985-GR-IV_4_3_3-p2
      *> rules: [1985-GR-IV.4.3.3-p2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.3 p2 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.3-p2, 1985-GR-IV.4.3.4-p3: a function is an
      * elementary item of category alphanumeric or numeric; an
      * alphanumeric function's size is its definition's; integer
      * and numeric functions are used in arithmetic expressions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FUNCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC               PIC X(5) VALUE "abcde".
       01  OUT-X             PIC X(8).
       01  N                 PIC 9(4).
       01  R                 PIC 9V9(4).
       01  N-E PIC ZZZ9.
       01  R-E PIC Z9.9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE(SRC) TO OUT-X.
           DISPLAY "UPPER=[" OUT-X "]".
           MOVE FUNCTION REVERSE(SRC)(2:3) TO OUT-X.
           DISPLAY "REFMOD=[" OUT-X "]".
           COMPUTE N = FUNCTION LENGTH(FUNCTION REVERSE(SRC)).
           MOVE N TO N-E
           DISPLAY "LEN-ALNUM-FN=" N-E.
           COMPUTE N = FUNCTION LENGTH(SRC) * 2 + 1.
           MOVE N TO N-E
           DISPLAY "INT-FN-IN-EXPR=" N-E.
           COMPUTE R = FUNCTION SQRT(2).
           MOVE R TO R-E
           DISPLAY "NUM-FN=" R-E.
           IF FUNCTION UPPER-CASE(SRC) = "ABCDE"
               DISPLAY "ALNUM-FN-COMPARE OK".
           EXIT PROGRAM.
       END PROGRAM FUNCAT.
      *>--- test
      *> id: pb5924-standard-data-format-default-85
      *> rules: [1985-GR-IV.4.3.4-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:IV.4.3.4 (cite.py: OK): "the standard data format must be used for data items other than integer and numeric functions"
      *> With no USAGE a numeric item is held in standard data format:
      *> its redefinition and its group read as its digit characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM               PIC 9(3) VALUE 123.
       01  NUM-X REDEFINES NUM PIC X(3).
       01  GRP.
           05  G-N           PIC 9(2) VALUE 45.
           05  G-A           PIC X(2) VALUE "AB".
       01  OUT-X             PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY NUM-X.
           MOVE GRP TO OUT-X.
           DISPLAY OUT-X.
           IF NUM-X = "123" DISPLAY "STANDARD".
           EXIT PROGRAM.
       END PROGRAM STDFMT.
      *>--- test
      *> id: 1985-GR-IV_4_3_4-p3
      *> rules: [1985-GR-IV.4.3.4-p3]
      *> portable: unverified
      *>---
      *> §1985:IV.4.3.4 p3 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). A refusal: the rule forbids line 12 of the
      *> program below, and WiseOwl refuses it at 85 with COBOL0900
      *> there; a compiler that accepts it fails. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.4-p3 REFUSAL: an integer function is used
      * only in an arithmetic expression; MOVE's sending operand is
      * not an arithmetic expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTMOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC               PIC X(5) VALUE "abcde".
       01  N                 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(SRC) TO N.
           DISPLAY N.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IV_4_3_4-p4
      *> rules: [1985-GR-IV.4.3.4-p4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.4 p4 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.4-p4: the size of an elementary or group item
      * is its number of standard data format characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ITMSIZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  GA            PIC X(2) VALUE "AB".
           05  GN            PIC 9(3) VALUE 123.
           05  GE            PIC ZZ9.99 VALUE "  4.50".
       01  OUT-X             PIC X(14).
       01  N                 PIC 9(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE N = FUNCTION LENGTH(G).
           MOVE N TO N-E
           DISPLAY "LEN-G=" N-E.
           COMPUTE N = FUNCTION LENGTH(GE).
           MOVE N TO N-E
           DISPLAY "LEN-GE=" N-E.
           MOVE G TO OUT-X.
           DISPLAY "[" OUT-X "]".
           EXIT PROGRAM.
       END PROGRAM ITMSIZ.
      *>--- test
      *> id: 1985-GR-IV_4_3_5-p1
      *> rules: [1985-GR-IV.4.3.5-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.5 p1 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.5-p1: operational signs on signed numeric items
      * and literals carry the algebraic value; editing signs show the
      * sign in an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-NUM             PIC S9(3) VALUE -12.
       01  U-NUM             PIC 9(3).
       01  ED-MINUS          PIC -ZZ9.
       01  ED-PLUS           PIC +ZZ9.
       01  ED-CR             PIC ZZ9CR.
       01  U-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD -5 TO S-NUM.
           MOVE S-NUM TO ED-MINUS ED-PLUS ED-CR.
           DISPLAY "MINUS=[" ED-MINUS "] PLUS=[" ED-PLUS "] CR=[" ED-CR
               "]".
           MOVE S-NUM TO U-NUM.
           MOVE U-NUM TO U-NUM-E
           DISPLAY "UNSIGNED=" U-NUM-E.
           IF S-NUM < 0 DISPLAY "NEGATIVE OK".
           MOVE 7 TO S-NUM.
           MOVE S-NUM TO ED-PLUS ED-CR.
           DISPLAY "PLUS=[" ED-PLUS "] CR=[" ED-CR "]".
           EXIT PROGRAM.
       END PROGRAM SIGNS.
      *>--- test
      *> id: g85_f04_01
      *> rules: [1985-GR-IV.4.3.6-1, 1985-GR-IV.4.3.6-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.6 GR1 - a numeric receiver: "The data is aligned by
      *> decimal point and is moved to the receiving digit positions with
      *> zero fill or truncation on either end as required"; with no
      *> explicit point the item "is treated as if it has an assumed
      *> decimal point immediately following its rightmost digit".
      *> Lines N1..N4 pin GR1: N1 truncates at both ends (123.456 into
      *> 99V9 is 23.4), N2 zero fills at both ends (1.5 into 999V99 is
      *> 001.50), N3 drops the fraction of a sender into an integer
      *> receiver with no point (12.75 into 999 is 012), N4 treats an
      *> integer sender as pointed after its last digit (1234 into 99V9
      *> is 34.0). A move that aligned by the right end, rounded, or
      *> left-justified would fail each line. N1 and N2 are shown through
      *> their group, whose DISPLAY transfers the item's character positions
      *> (the assumed point occupies none), so no implementor conversion of
      *> a numeric operand (§1985:VI.6.10.4 GR1) enters the expected text.
      *> §1985:IV.4.3.6 GR2 - a numeric edited receiver: "aligned by
      *> decimal point with zero fill or truncation at either end as
      *> required within the receiving character positions",
      *> "except where editing requirements cause replacement of the
      *> leading zeros". E1 zero fills (001.50), E2 has the leading
      *> zeros replaced by Z editing (  1.50), E3 truncates both ends
      *> (12345.678 into Z9.9 is 45.6), E4 has no point so the fraction
      *> drops (7.9 into ZZZ is two spaces and 7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S4  PIC 9(4) VALUE 1234.
       01  G-N1.
           05  N1  PIC 99V9 VALUE 0.
       01  G-N2.
           05  N2  PIC 999V99 VALUE 0.
       01  N3  PIC 999 VALUE 0.
       01  E1  PIC 999.99.
       01  E2  PIC ZZ9.99.
       01  E3  PIC Z9.9.
       01  E4  PIC ZZZ.
       01  N3-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123.456 TO N1.
           DISPLAY "N1 " G-N1.
           MOVE 1.5 TO N2.
           DISPLAY "N2 " G-N2.
           MOVE 12.75 TO N3.
           MOVE N3 TO N3-E
           DISPLAY "N3 " N3-E.
           MOVE S4 TO N1.
           DISPLAY "N4 " G-N1.
           MOVE 1.5 TO E1.
           DISPLAY "E1 [" E1 "]".
           MOVE 1.5 TO E2.
           DISPLAY "E2 [" E2 "]".
           MOVE 12345.678 TO E3.
           DISPLAY "E3 [" E3 "]".
           MOVE 7.9 TO E4.
           DISPLAY "E4 [" E4 "]".
           EXIT PROGRAM.
       END PROGRAM G85F0401.
      *>--- test
      *> id: 1985-GR-IV_4_3_6-3
      *> rules: [1985-GR-IV.4.3.6-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.6 GR3 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-04.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.6-3: alphanumeric, alphanumeric edited and
      * alphabetic receivers: aligned leftmost, space fill or
      * truncation on the right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANALGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AN4               PIC X(4).
       01  AB4               PIC A(4).
       01  AE5               PIC XXBXX.
       01  NUM2              PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO AN4.
           DISPLAY "AN-SHORT=[" AN4 "]".
           MOVE "ABCDEF" TO AN4.
           DISPLAY "AN-LONG=[" AN4 "]".
           MOVE NUM2 TO AN4.
           DISPLAY "AN-FROM-NUM=[" AN4 "]".
           MOVE "XY" TO AB4.
           DISPLAY "AB-SHORT=[" AB4 "]".
           MOVE "PQRSTU" TO AB4.
           DISPLAY "AB-LONG=[" AB4 "]".
           MOVE "ABC" TO AE5.
           DISPLAY "AE-SHORT=[" AE5 "]".
           MOVE "ABCDEFG" TO AE5.
           DISPLAY "AE-LONG=[" AE5 "]".
           EXIT PROGRAM.
       END PROGRAM ANALGN.
      *>--- test
      *> id: 1985-GR-IV_4_3_6-p1
      *> rules: [1985-GR-IV.4.3.6-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.6 p1 (CONCEPT OF COMPUTER INDEPENDENT DATA
      *> DESCRIPTION). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-99.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R2CAT.
      * 1985 IV.4.3.6 p1: positioning depends on the category of
      * the receiving item. One sending value, two receivers.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(2) VALUE "12".
       01 N PIC 9(4).
       01 A PIC X(4).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE S TO N.
           MOVE S TO A.
           MOVE N TO N-E
           DISPLAY "N=[" N-E "] A=[" A "]".
           EXIT PROGRAM.
       END PROGRAM R2CAT.
      *>--- test
      *> id: g85_bf04_01
      *> rules: [1985-GR-IV.4.3.7-1, 1985-GR-IV.4.3.7-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.7 GR1 - synchronization by the SYNCHRONIZED clause
      *> §1985:IV.4.3.7 GR2 - synchronization without the clause
      * R1, R2 and R3 carry SYNC, SYNC LEFT and SYNCHRONIZED RIGHT
      * (GR1): the program must be accepted at 85 and each synchronized
      * item must hold its own value while its neighbours keep theirs
      * ("no other data item occupies any of the character positions",
      * VI.5.13.4 GR1), and "the original size of the item, as shown in
      * the PICTURE clause" is used for truncation (VI.5.13.4 GR5):
      * 12345 into S9(4) gives +2345. R4 and R5 carry no clause (GR2):
      * the programmer organizes the data (binary item first in R4);
      * both store and return +4321. The LENGTH lines are what GR2's
      * last paragraph leaves to the implementor ("Each implementor who
      * provides for special types of alignment will specify the precise
      * interpretations"); the returned value "includes implicit FILLER
      * characters, if any" (A.2.19.4 RV3). WiseOwl COBOL documents NO
      * alignment and NO implicit FILLER (docs/conformance DOC-A.1-195)
      * and a 2-byte S9(4) COMP item (DOC-A.1-205, DOC-A.1-208), so
      * ITEM=2 and every record is 1 + 2 + 1 = 4. A layout that padded
      * the SYNC item to a 2-byte boundary answers 5 or 6 on LEN1-LEN3;
      * a truncation by storage width instead of PICTURE answers +12345
      * on R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0401.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
           05 R1A PIC X VALUE "A".
           05 R1B PIC S9(4) COMP SYNC.
           05 R1C PIC X VALUE "C".
       01 R2.
           05 R2A PIC X VALUE "A".
           05 R2B PIC S9(4) COMP SYNC LEFT.
           05 R2C PIC X VALUE "C".
       01 R3.
           05 R3A PIC X VALUE "A".
           05 R3B PIC S9(4) COMP SYNCHRONIZED RIGHT.
           05 R3C PIC X VALUE "C".
      * R4: no SYNCHRONIZED clause, the binary item placed first by
      * the programmer (way (2) of IV.4.3.7).
       01 R4.
           05 R4B PIC S9(4) COMP.
           05 R4A PIC X VALUE "A".
           05 R4C PIC X VALUE "C".
      * R5: no SYNCHRONIZED clause and no organizing.
       01 R5.
           05 R5A PIC X VALUE "A".
           05 R5B PIC S9(4) COMP.
           05 R5C PIC X VALUE "C".
       01 W-NUM PIC S9(4) SIGN LEADING SEPARATE.
       01 W-LEN PIC 9(4).
       01  W-NUM-E PIC +9999.
       01  W-LEN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 12345 TO R1B.
           MOVE R1B TO W-NUM.
           MOVE W-NUM TO W-NUM-E
           DISPLAY "R1=" R1A " " W-NUM-E " " R1C.
           MOVE -17 TO R2B.
           MOVE R2B TO W-NUM.
           MOVE W-NUM TO W-NUM-E
           DISPLAY "R2=" R2A " " W-NUM-E " " R2C.
           MOVE 999 TO R3B.
           ADD 1 TO R3B.
           MOVE R3B TO W-NUM.
           MOVE W-NUM TO W-NUM-E
           DISPLAY "R3=" R3A " " W-NUM-E " " R3C.
           MOVE 4321 TO R4B R5B.
           MOVE R4B TO W-NUM.
           MOVE W-NUM TO W-NUM-E
           DISPLAY "R4=" R4A " " W-NUM-E " " R4C.
           MOVE R5B TO W-NUM.
           MOVE W-NUM TO W-NUM-E
           DISPLAY "R5=" R5A " " W-NUM-E " " R5C.
           COMPUTE W-LEN = FUNCTION LENGTH (R1B).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "ITEM=" W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH (R1).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEN1=" W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH (R2).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEN2=" W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH (R3).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEN3=" W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH (R4).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEN4=" W-LEN-E.
           COMPUTE W-LEN = FUNCTION LENGTH (R5).
           MOVE W-LEN TO W-LEN-E
           DISPLAY "LEN5=" W-LEN-E.
           EXIT PROGRAM.
       END PROGRAM G85BF0401.
      *>--- test
      *> id: 1985-GR-IV_4_3_8-p2
      *> rules: [1985-GR-IV.4.3.8-p2, 1985-SR-IV.4.3.8.1-4]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8 p2; §1985:IV.4.3.8.1 SR4 (CONCEPT OF COMPUTER
      *> INDEPENDENT DATA DESCRIPTION). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-05.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.8-p2, 1985-SR-IV.4.3.8.1-4: the same name in a
      * containing and a contained program; each reference resolves to
      * the resource described in the program containing it; a
      * contained program without its own X sees the GLOBAL one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05OUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X           PIC X(5) VALUE "OUTER" GLOBAL.
       PROCEDURE DIVISION.
       PA.
           DISPLAY "OUT=" X.
           CALL "S05IN1".
           CALL "S05IN2".
           GO TO PB.
       PB.
           DISPLAY "OUT-PB".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05IN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X           PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       PA.
           DISPLAY "IN1=" X.
           GO TO PB.
       PB.
           DISPLAY "IN1-PB".
           EXIT PROGRAM.
       END PROGRAM S05IN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05IN2.
       PROCEDURE DIVISION.
       PA.
           DISPLAY "IN2=" X.
           EXIT PROGRAM.
       END PROGRAM S05IN2.
       END PROGRAM S05OUT.
      *>--- test
      *> id: 1985-GR-IV_4_3_8-p3
      *> rules: [1985-GR-IV.4.3.8-p3, 1985-GR-IV.4.3.8.3.1-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8 p3; §1985:IV.4.3.8.3.1 p1 (CONCEPT OF COMPUTER
      *> INDEPENDENT DATA DESCRIPTION). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-05.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * 1985-GR-IV.4.3.8-p3, 1985-GR-IV.4.3.8.3.1-p1: a function's
      * value is determined by its arguments for that reference; a
      * function-identifier references the resulting data item, and a
      * reference-modifier applies to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S05FUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N           PIC 99.
       77  W           PIC X(5) VALUE "abcde".
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = FUNCTION MOD (11 3).
           MOVE N TO N-E
           DISPLAY "MOD11=" N-E.
           COMPUTE N = FUNCTION MOD (17 5).
           MOVE N TO N-E
           DISPLAY "MOD17=" N-E.
           COMPUTE N = FUNCTION MAX (4 9 2).
           MOVE N TO N-E
           DISPLAY "MAX=" N-E.
           DISPLAY "UP=" FUNCTION UPPER-CASE (W).
           DISPLAY "UPR=" FUNCTION UPPER-CASE (W) (2:3).
           EXIT PROGRAM.
       END PROGRAM S05FUNC.
