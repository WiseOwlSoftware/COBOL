*>--- conformance-case
*> id: w61b_pb1166_picture_identity
*> rules: [GR-9.3.6-L3.3, SR-14.8.2.2-1, GR-14.8.2.3.2-L2.2,
*>    GR-14.8.3.3-L2.1, GR-14.8.3.3-L2.2, GR-14.8.3.3-L2.3,
*>    GR-14.8.3.3-L3.2, GR-14.8.3.3-L3.3, 2014-GR-9.3.6-L3.3,
*>    2014-SR-14.8.1.2.1-L2.2, 2014-GR-9.3.5.2-3, 2014-GR-9.3.5.2-4,
*>    2014-SR-14.8.2.2-L2.1, 2014-SR-14.8.2.2-L2.2,
*>    2014-SR-14.8.2.2-L2.3, 2014-SR-14.8.2.2-L3.3, SR-14.8.2.1-p2,
*>    2014-SR-14.8.1-p2, 2002-SR-14.7.2.2-L2.1, 2002-SR-14.7.1.2.1-L2.2,
*>    2002-SR-14.7.2.2-L2.3,
*>    2002-GR-14.8.22.3-4, 2014-GR-14.9.22.3-4, GR-14.9.23.4-4,
*>    2002-SR-14.7.2.2-L2.2, 2002-SR-14.7.2.2-L3.3]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB1166 - "the same PICTURE clause" across source
      *> elements, and the bit / national group pairing, the ACCEPT half.
      *>   cite.py --check 14.8.2.3.2 "Currency symbols match if and only
      *>     if the corresponding currency strings are the same"  OK 2) a)
      *>   cite.py --check 14.8.2.3.2 "Comma picture symbols match if and
      *>     only if the DECIMAL-POINT IS COMMA clause is in effect for both
      *>     the activating and the activated runtime elements or for
      *>     neither of them"                                      OK 2) b)
      *>   cite.py --check 14.8.2.3.2 "A bit group item matches an
      *>     elementary bit data item described with the same number of
      *>     boolean positions"                                    OK 2) b)
      *>   cite.py --check 14.8.3.3 "A national group item matches an
      *>     elementary data item of usage national described with the
      *>     same number of national character positions"          OK 3)
      *>   cite.py --check 14.8.2.1 "A bit group or national group is
      *>     treated as an elementary item"                        OK NOTE
      *> Legs, each derived from the rule, each able to fail:
      *>  CUR  the program's symbol U and the class's symbol $ both stand
      *>       for "USD" - different SYMBOLS, the same currency STRING, so
      *>       rule 2 a) makes the pictures match: the RETURNING compiles
      *>       and delivers the class's 12,34 edited as " USD12,34" under
      *>       the receiver's own U9.99 mask (a refusal, or a mask read in
      *>       the other alphabet, fails the leg).
      *>  DPC  DECIMAL-POINT IS COMMA is in effect for BOTH elements, so
      *>       rule 2 b) makes Z9,99 match Z9,99: 12,34 arrives as 12,34.
      *>  PER  the same rule for the period symbol (14.8.3.3 "Period
      *>       picture symbols match"), an insertion character here:
      *>       1234 arrives as 1.234.
      *>  NG   a national group BY REFERENCE into a PIC N(5) formal and a
      *>       PIC N(5) argument into a national-group formal: 5 national
      *>       positions each side, so "Additionally" c) makes them match.
      *>       The callee sees the caller's five characters in order and
      *>       its store comes home in order - the elementary alphabet on
      *>       both ends (the storage image would interleave NUL bytes).
      *>  BG   the bit twin: GROUP-USAGE BIT of 8 boolean positions against
      *>       PIC 1(8) USAGE BIT, "Additionally" b).
      *>  RN   a national group RETURNING into a PIC N(5) receiver and the
      *>       reverse, §2023:14.8.3.3 "Additionally" 3), CALL ... AS NESTED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BPB1166.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS W61BPB1166C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE W61BPB1166C.
       01 RCUR PIC UUU9,99.
       01 RDPC PIC Z9,99.
       01 RPER PIC 9.999.
       01 GN GROUP-USAGE NATIONAL.
          05 GN1 PIC N(2).
          05 GN2 PIC N(3).
       01 EN PIC N(5).
       01 GB GROUP-USAGE BIT.
          05 GB1 PIC 1(4).
          05 GB2 PIC 1(4).
       01 EB PIC 1(8) USAGE BIT.
       01  GN1-E PIC X(2).
       01  GN2-E PIC X(3).
       01  EN-E PIC X(5).
       01  GB1-E PIC X(4).
       01  GB2-E PIC X(4).
       01  EB-E PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE W61BPB1166C "NEW" RETURNING O
           INVOKE O "GETC" RETURNING RCUR
           DISPLAY "CUR [" RCUR "]"
           INVOKE O "GETD" RETURNING RDPC
           DISPLAY "DPC [" RDPC "]"
           INVOKE O "GETP" RETURNING RPER
           DISPLAY "PER [" RPER "]"
           MOVE N"VWXYZ" TO GN
           INVOKE O "TAKEN" USING GN
           IF GN1 = N"KL"
               MOVE "KL" TO GN1-E
           ELSE
               MOVE ALL "?" TO GN1-E
           END-IF
           IF GN2 = N"MNO"
               MOVE "MNO" TO GN2-E
           ELSE
               MOVE ALL "?" TO GN2-E
           END-IF
           DISPLAY "NG1 [" GN1-E "][" GN2-E "]"
           MOVE N"PQRST" TO EN
           INVOKE O "TAKEG" USING EN
           IF EN = N"UVRST"
               MOVE "UVRST" TO EN-E
           ELSE
               MOVE ALL "?" TO EN-E
           END-IF
           DISPLAY "NG2 [" EN-E "]"
           MOVE B"11000011" TO GB
           INVOKE O "TAKEB" USING GB
           MOVE GB1 TO GB1-E
           MOVE GB2 TO GB2-E
           DISPLAY "BG1 [" GB1-E "][" GB2-E "]"
           MOVE B"10100101" TO EB
           INVOKE O "TAKEBG" USING EB
           MOVE EB TO EB-E
           DISPLAY "BG2 [" EB-E "]"
           CALL "W61BRN" AS NESTED RETURNING GN
           IF GN1 = N"AB"
               MOVE "AB" TO GN1-E
           ELSE
               MOVE ALL "?" TO GN1-E
           END-IF
           IF GN2 = N"CDE"
               MOVE "CDE" TO GN2-E
           ELSE
               MOVE ALL "?" TO GN2-E
           END-IF
           DISPLAY "RN1 [" GN1-E "][" GN2-E "]"
           CALL "W61BRG" AS NESTED RETURNING EN
           IF EN = N"FGHIJ"
               MOVE "FGHIJ" TO EN-E
           ELSE
               MOVE ALL "?" TO EN-E
           END-IF
           DISPLAY "RN2 [" EN-E "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BRN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC N(5).
       PROCEDURE DIVISION RETURNING LN.
       P.
           MOVE N"ABCDE" TO LN
           GOBACK.
       END PROGRAM W61BRN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG GROUP-USAGE NATIONAL.
          05 LG1 PIC N(2).
          05 LG2 PIC N(3).
       PROCEDURE DIVISION RETURNING LG.
       P.
           MOVE N"FG" TO LG1
           MOVE N"HIJ" TO LG2
           GOBACK.
       END PROGRAM W61BRG.
       END PROGRAM W61BPB1166.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BPB1166C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC $$$9,99.
       PROCEDURE DIVISION RETURNING LC.
           MOVE 12,34 TO LC.
       END METHOD GETC.
       METHOD-ID. GETD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LD PIC Z9,99.
       PROCEDURE DIVISION RETURNING LD.
           MOVE 12,34 TO LD.
       END METHOD GETD.
       METHOD-ID. GETP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP PIC 9.999.
       PROCEDURE DIVISION RETURNING LP.
           MOVE 1234 TO LP.
       END METHOD GETP.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKEN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  PN-E PIC X(5).
       LINKAGE SECTION.
       01 PN PIC N(5).
       PROCEDURE DIVISION USING PN.
           IF PN = N"VWXYZ"
               MOVE "VWXYZ" TO PN-E
           ELSE
               MOVE ALL "?" TO PN-E
           END-IF
           DISPLAY "TAKEN sees [" PN-E "]"
           MOVE N"KLMNO" TO PN.
       END METHOD TAKEN.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  PG1-E PIC X(2).
       01  PG2-E PIC X(3).
       LINKAGE SECTION.
       01 PG GROUP-USAGE NATIONAL.
          05 PG1 PIC N(2).
          05 PG2 PIC N(3).
       PROCEDURE DIVISION USING PG.
           IF PG1 = N"PQ"
               MOVE "PQ" TO PG1-E
           ELSE
               MOVE ALL "?" TO PG1-E
           END-IF
           IF PG2 = N"RST"
               MOVE "RST" TO PG2-E
           ELSE
               MOVE ALL "?" TO PG2-E
           END-IF
           DISPLAY "TAKEG sees [" PG1-E "][" PG2-E "]"
           MOVE N"UV" TO PG1.
       END METHOD TAKEG.
       METHOD-ID. TAKEB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  PE-E PIC X(8).
       LINKAGE SECTION.
       01 PE PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING PE.
           MOVE PE TO PE-E
           DISPLAY "TAKEB sees [" PE-E "]"
           MOVE B"11110000" TO PE.
       END METHOD TAKEB.
       METHOD-ID. TAKEBG.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  PB1-E PIC X(4).
       01  PB2-E PIC X(4).
       LINKAGE SECTION.
       01 PB GROUP-USAGE BIT.
          05 PB1 PIC 1(4).
          05 PB2 PIC 1(4).
       PROCEDURE DIVISION USING PB.
           MOVE PB1 TO PB1-E
           MOVE PB2 TO PB2-E
           DISPLAY "TAKEBG sees [" PB1-E "][" PB2-E "]"
           MOVE B"0000" TO PB1.
       END METHOD TAKEBG.
       END OBJECT.
       END CLASS W61BPB1166C.
