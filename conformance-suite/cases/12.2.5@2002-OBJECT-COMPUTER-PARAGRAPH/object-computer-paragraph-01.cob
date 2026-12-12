      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2obj01_object_computer_contained
      *> rules: [2002-GR-12.2.5.3-1]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.5.3 GR1 - "All clauses of the OBJECT-COMPUTER
      *> paragraph apply to the source unit in which they are
      *> explicitly or implicitly specified and to any source unit
      *> contained within that source unit."
      *>   cite.py --check "§2002:12.2.5.3 GR1" "All clauses of the
      *>   OBJECT-COMPUTER paragraph apply to the source unit in which
      *>   they are explicitly or implicitly specified and to any
      *>   source unit contained within that source unit" -> OK
      *> G2OBJ01 specifies both optional clauses: PROGRAM COLLATING
      *> SEQUENCE IS REV, ALPHABET REV IS "B" "A", and CHARACTER
      *> CLASSIFICATION IS TR, LOCALE TR IS "tr-TR". G2OBJ1A is
      *> contained in it and G2OBJ1B in G2OBJ1A; neither may have a
      *> configuration section (§2002:12.2.2 SR1), so each has the
      *> clauses only through GR1. Each unit runs the same three legs.
      *> REL - "A" > "B" under REV: §2002:12.2.6.3 GR7k puts "B" at
      *>   position 1 and "A" at 2 ("in ascending sequence"), every
      *>   other character after them; §2002:12.2.5.3 GR11a uses
      *>   the program collating sequence for the relation, so the
      *>   condition is true (native order would make it false).
      *> 88  - C = "B" against 88 VALUE "A" THRU "C": under REV "B"
      *>   (1) is below "A" (2), so outside the range (GR11 b); the
      *>   condition is false (native order makes it true).
      *> UP  - FUNCTION UPPER-CASE("i") under the tr-TR LC_CTYPE
      *>   (§2002:12.2.5.3 GR7a is the dotted capital I, not "I";
      *>   with no classification in effect it would be "I".
      *> Derived output:
      *>   L0-REL=REV L0-88=REV L0-UP=TR  (G2OBJ01, own clauses)
      *>   L1-REL=REV L1-88=REV L1-UP=TR   (directly contained, GR1)
      *>   L2-REL=REV L2-88=REV L2-UP=TR   (indirectly contained, GR1)
      *> one value per line. A compiler that applied either clause to
      *> its own unit only would print NAT on the L1/L2 lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           CHARACTER CLASSIFICATION IS TR
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A"
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 C PIC X VALUE "B".
          88 IN-AC VALUE "A" THRU "C".
       01 S PIC X(4).
       PROCEDURE DIVISION.
           IF X > "B" DISPLAY "L0-REL=REV"
           ELSE DISPLAY "L0-REL=NAT".
           IF IN-AC DISPLAY "L0-88=NAT"
           ELSE DISPLAY "L0-88=REV".
           MOVE FUNCTION UPPER-CASE("i") TO S
           IF S(1:1) = "I" DISPLAY "L0-UP=NAT"
           ELSE DISPLAY "L0-UP=TR".
           CALL "G2OBJ1A".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ1A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 C PIC X VALUE "B".
          88 IN-AC VALUE "A" THRU "C".
       01 S PIC X(4).
       PROCEDURE DIVISION.
           IF X > "B" DISPLAY "L1-REL=REV"
           ELSE DISPLAY "L1-REL=NAT".
           IF IN-AC DISPLAY "L1-88=NAT"
           ELSE DISPLAY "L1-88=REV".
           MOVE FUNCTION UPPER-CASE("i") TO S
           IF S(1:1) = "I" DISPLAY "L1-UP=NAT"
           ELSE DISPLAY "L1-UP=TR".
           CALL "G2OBJ1B".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ1B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       01 C PIC X VALUE "B".
          88 IN-AC VALUE "A" THRU "C".
       01 S PIC X(4).
       PROCEDURE DIVISION.
           IF X > "B" DISPLAY "L2-REL=REV"
           ELSE DISPLAY "L2-REL=NAT".
           IF IN-AC DISPLAY "L2-88=NAT"
           ELSE DISPLAY "L2-88=REV".
           MOVE FUNCTION UPPER-CASE("i") TO S
           IF S(1:1) = "I" DISPLAY "L2-UP=NAT"
           ELSE DISPLAY "L2-UP=TR".
           GOBACK.
       END PROGRAM G2OBJ1B.
       END PROGRAM G2OBJ1A.
       END PROGRAM G2OBJ01.
      *>--- test
      *> id: g2obj03_collating_relation_88_control
      *> rules: [2002-GR-12.2.5.3-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.5.3 GR11 - "The alphanumeric program collating
      *> sequence and national program collating sequence are used to
      *> determine the truth value of any alphanumeric comparisons and
      *> national comparisons, respectively, that are: a) Explicitly
      *> specified in relation conditions. b) Explicitly specified in
      *> condition-name conditions. c) Implicitly specified by the
      *> presence of a CONTROL clause in a report description entry."
      *>   cite.py --check "§2002:12.2.5.3 GR11" "Explicitly specified
      *>   in relation conditions" -> OK
      *>   cite.py --check "§2002:12.2.5.3 GR11" "Implicitly specified
      *>   by the presence of a CONTROL clause in a report description
      *>   entry" -> OK
      *> The sequences: ALPHABET AREV IS "B" "A" ALSO "X" and ALPHABET
      *> NREV FOR NATIONAL IS N"B" N"A". By §2002:12.2.6.3 GR7k the
      *> literals take ascending positions in order of appearance (B 1,
      *> A 2), ALSO puts "X" at the same position as "A", and every
      *> unnamed character follows them in native order.
      *> a) relation, alphanumeric:
      *>   WS-REL  "A" > "B"        true under AREV   -> REV
      *>   WS-EQ   "A" = "X"        same position: equal -> REV
      *>   CD-REL  the CD field IN-Q (SYMBOLIC QUEUE) = "A" > "B" -> REV
      *> a) relation, national:
      *>   NAT-REL N"A" > N"B"      true under NREV   -> REV
      *> b) condition-name, 88 VALUE "A" THRU "C" holding "B":
      *>   "B" (1) is below "A" (2), outside the range -> false -> REV
      *>   WS-88 on working storage, CD-88 on the record under the CD
      *> c) CONTROL: RD R1 CONTROL IS CK; GENERATE with CK = "A", "X",
      *>   "B". §2002:13.16.15.3 GR3 tests each control "for equality
      *>   with the corresponding prior control"; under AREV "X" equals
      *>   the prior "A", so the second GENERATE breaks nothing and the
      *>   third ("B") breaks; TERMINATE breaks once more (GR5). The
      *>   USE BEFORE REPORTING section of the control footing prints
      *>   CTL-BREAK each time the footing is produced:
      *>   CTL-GEN-A CTL-GEN-X CTL-GEN-B CTL-BREAK CTL-TERM CTL-BREAK
      *> Every leg prints NAT (or breaks at "X" too) under the native
      *> sequence. The communication facility is obsolete at 2002
      *> (COBOL0903 warning).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS AREV
               FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET AREV IS "B" "A" ALSO "X"
           ALPHABET NREV FOR NATIONAL IS N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "g2obj03.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A             PIC X VALUE "A".
       01  W-C             PIC X VALUE "B".
           88 W-IN-AC      VALUE "A" THRU "C".
       01  N-A             PIC N VALUE N"A".
       01  CK              PIC X.
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE COUNT IS IN-CNT.
       01  IN-REC.
           05 IN-K         PIC X.
              88 IN-AC     VALUE "A" THRU "C".
           05 FILLER       PIC X(86).
       REPORT SECTION.
       RD  R1 CONTROL IS CK.
       01  R1-DET TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE CK.
       01  R1-CF TYPE CONTROL FOOTING CK.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "BREAK".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SECT SECTION.
           USE BEFORE REPORTING R1-CF.
       CF-PARA.
           DISPLAY "CTL-BREAK".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           IF W-A > "B" DISPLAY "WS-REL=REV"
           ELSE DISPLAY "WS-REL=NAT" END-IF
           IF W-A = "X" DISPLAY "WS-EQ=REV"
           ELSE DISPLAY "WS-EQ=NAT" END-IF
           MOVE "A" TO IN-Q
           IF IN-Q > "B" DISPLAY "CD-REL=REV"
           ELSE DISPLAY "CD-REL=NAT" END-IF
           IF N-A > N"B" DISPLAY "NAT-REL=REV"
           ELSE DISPLAY "NAT-REL=NAT" END-IF
           IF W-IN-AC DISPLAY "WS-88=NAT"
           ELSE DISPLAY "WS-88=REV" END-IF
           MOVE "B" TO IN-K
           IF IN-AC DISPLAY "CD-88=NAT"
           ELSE DISPLAY "CD-88=REV" END-IF
           OPEN OUTPUT RPT
           INITIATE R1
           MOVE "A" TO CK
           DISPLAY "CTL-GEN-A"
           GENERATE R1-DET
           MOVE "X" TO CK
           DISPLAY "CTL-GEN-X"
           GENERATE R1-DET
           MOVE "B" TO CK
           DISPLAY "CTL-GEN-B"
           GENERATE R1-DET
           DISPLAY "CTL-TERM"
           TERMINATE R1
           CLOSE RPT
           GOBACK.
       END PROGRAM G2OBJ03.
      *>--- test
      *> id: g2obj04_collating_locale
      *> rules: [2002-GR-12.2.5.3-11]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.5.3 GR11, last sentence - "When alphabet-name-1 or
      *> alphabet-name-2, or both, is associated with a locale, locale
      *> category LC_COLLATE is used to carry out these comparisons."
      *>   cite.py --check "§2002:12.2.5.3 GR11" "locale category
      *>   LC_COLLATE is used to carry out these comparisons" -> OK
      *> The program collating sequence is ESA, ALPHABET ESA IS LOCALE
      *> ES, LOCALE ES IS "es-ES": an alphabet associated with a named
      *> locale. The comparison is then locale-based
      *> (§2002:8.8.4.1.1.6.2, "the collating sequence defined by
      *> category LC_COLLATE"). In the es-ES collation (CLDR) letters
      *> differ first by letter and only then by case, so "a" < "b"
      *> and "b" < "B" < "c"; the native (code-point) order puts every
      *> capital before every small letter ("B" < "a").
      *>   REL  "a" < "B"  (relation, a)    locale true  -> LOC
      *>   88   "B" in 88 VALUE "a" THRU "c" (condition-name, b):
      *>        "a" < "B" < "c" under the locale, so true -> LOC
      *> Derived output: LOC-REL=LOC, LOC-88=LOC. Under the native
      *> sequence both print NAT. The CONTROL leg (c) and the
      *> literal-phrase sequences are g2obj03_collating_relation_88_
      *> control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS ESA.
       SPECIAL-NAMES.
           ALPHABET ESA IS LOCALE ES
           LOCALE ES IS "es-ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A             PIC X VALUE "a".
       01  W-B             PIC X VALUE "B".
           88 W-IN-AC      VALUE "a" THRU "c".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-A < "B" DISPLAY "LOC-REL=LOC"
           ELSE DISPLAY "LOC-REL=NAT" END-IF
           IF W-IN-AC DISPLAY "LOC-88=LOC"
           ELSE DISPLAY "LOC-88=NAT" END-IF
           STOP RUN.
      *>--- test
      *> id: g2obj02_classification_cd_record
      *> rules: [2002-GR-12.2.5.3-7]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:12.2.5.3 GR7 - "When the CHARACTER CLASSIFICATION clause
      *> is specified, the cultural convention specification LC_CTYPE
      *> from the specified locales are used for: a) the uppercase and
      *> lowercase mappings of characters for the UPPER-CASE and
      *> LOWER-CASE intrinsic functions. b) the classification of
      *> characters for class tests ALPHABETIC, ALPHABETIC-LOWER,
      *> ALPHABETIC-UPPER, ..."
      *>   cite.py --check "§2002:12.2.5.3 GR7" "the uppercase and
      *>   lowercase mappings of characters for the UPPER-CASE and
      *>   LOWER-CASE intrinsic functions" -> OK
      *>   cite.py --check "§2002:12.2.5.3 GR7" "the classification of
      *>   characters for class tests ALPHABETIC, ALPHABETIC-LOWER,
      *>   ALPHABETIC-UPPER" -> OK
      *> At 2002 the operands include the communication section: a CD
      *> field (IN-Q, the SYMBOLIC QUEUE) and the record under the CD
      *> (IN-K). The same legs run on a working-storage item (W-K).
      *> The classification is tr-TR, where the case pairs are
      *> i / dotted capital I and dotless small i / I.
      *> Legs (CD- on the CD entry, WS- on working storage):
      *>  UP    UPPER-CASE("i") is the dotted capital I, not "I" (a)
      *>  LO    LOWER-CASE("I") is the dotless small i, not "i" (a)
      *>  ALPHA dotless i IS ALPHABETIC: true, it is alphabetic in the
      *>        LC_CTYPE (§2002:8.8.4.1.3.3 GR2 b1); without a locale
      *>        only A-Z, a-z and space qualify (b2), so false
      *>  LOWER dotless i IS ALPHABETIC-LOWER: true (c1; c2 false)
      *>  UPPER dotted capital I IS ALPHABETIC-UPPER: true (d1; d2
      *>        false)
      *> Derived output: CD-UP=TR CD-LO=TR CD-ALPHA=yes CD-LOWER=yes
      *> CD-UPPER=yes WS-UP=TR WS-LO=TR WS-ALPHA=yes WS-LOWER=yes
      *> WS-UPPER=yes, one per line. Each leg prints NAT or no when no
      *> classification is in effect. The record under an input CD
      *> shares the CD area (IN-K overlays the first character of
      *> IN-Q), so every leg moves its own value before it tests it.
      *> The communication facility is obsolete at 2002 (COBOL0903
      *> warning). Non-ASCII appears only inside literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OBJ02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(12).
       01  W-K             PIC X.
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           MESSAGE COUNT IS IN-CNT.
       01  IN-REC.
           05 IN-K         PIC X.
           05 FILLER       PIC X(86).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "i" TO IN-Q
           MOVE FUNCTION UPPER-CASE(IN-Q) TO S
           IF S(1:1) = "I" DISPLAY "CD-UP=NAT"
           ELSE DISPLAY "CD-UP=TR" END-IF
           MOVE "I" TO IN-K
           MOVE FUNCTION LOWER-CASE(IN-K) TO S
           IF S(1:1) = "i" DISPLAY "CD-LO=NAT"
           ELSE DISPLAY "CD-LO=TR" END-IF
           MOVE "ı" TO IN-K
           IF IN-K IS ALPHABETIC DISPLAY "CD-ALPHA=yes"
           ELSE DISPLAY "CD-ALPHA=no" END-IF
           IF IN-K IS ALPHABETIC-LOWER DISPLAY "CD-LOWER=yes"
           ELSE DISPLAY "CD-LOWER=no" END-IF
           MOVE "İ" TO IN-K
           IF IN-K IS ALPHABETIC-UPPER DISPLAY "CD-UPPER=yes"
           ELSE DISPLAY "CD-UPPER=no" END-IF
           MOVE "i" TO W-K
           MOVE FUNCTION UPPER-CASE(W-K) TO S
           IF S(1:1) = "I" DISPLAY "WS-UP=NAT"
           ELSE DISPLAY "WS-UP=TR" END-IF
           MOVE "I" TO W-K
           MOVE FUNCTION LOWER-CASE(W-K) TO S
           IF S(1:1) = "i" DISPLAY "WS-LO=NAT"
           ELSE DISPLAY "WS-LO=TR" END-IF
           MOVE "ı" TO W-K
           IF W-K IS ALPHABETIC DISPLAY "WS-ALPHA=yes"
           ELSE DISPLAY "WS-ALPHA=no" END-IF
           IF W-K IS ALPHABETIC-LOWER DISPLAY "WS-LOWER=yes"
           ELSE DISPLAY "WS-LOWER=no" END-IF
           MOVE "İ" TO W-K
           IF W-K IS ALPHABETIC-UPPER DISPLAY "WS-UPPER=yes"
           ELSE DISPLAY "WS-UPPER=no" END-IF
           STOP RUN.
