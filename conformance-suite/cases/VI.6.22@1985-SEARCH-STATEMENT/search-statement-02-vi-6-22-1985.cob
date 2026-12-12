      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_pb212_operand_class_screens
      *> rules: [1985-SR-VI.6.22.3-2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb212_operand_class_screens, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VI.6.22.3 SR2 "║Identifier-2 must reference a
      *>     data item described as USAGE IS INDEX or as a"
      *> ISO 14.9.17.3 SR1, 14.9.37.3 SR5, 14.9.39.3 SR1-SR4 and 14.9.28.3
      *> SR2: the LEGAL shape of every class-closed operand position the
      *> ONE operand-class screen guards (kb/Work PB210, PB211, PB212).
      *> Expected values from the general rules: 14.9.17.4 GR2 (selector
      *> 1..n picks the n-th name), 14.9.37.4 GR3 b) (an integer VARYING
      *> item is incremented by one with the search index; an index data
      *> item by the same amount), 14.9.39.4 GR2 (index-name receiver
      *> from an integer operand; numeric receiver from index-name-2 gets
      *> the occurrence number), 14.9.28.4 (a scaled induction variable).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212P8585.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 OCCURS 5 INDEXED BY IX1 PIC X.
       01 T2.
          05 E2 OCCURS 5 INDEXED BY IX2 PIC 9.
       01 SEL  PIC 9 VALUE 2.
       01 SELB PIC S9(4) COMP VALUE 3.
       01 N    PIC 9(4).
       01 VI   PIC 9(2) VALUE 0.
       01 IXD  USAGE INDEX.
       01 IXD2 USAGE INDEX.
       01 PV   PIC 9V9.
       01  VI-E PIC Z9.
       01  N-E PIC ZZZ9.
       01  E2-E1 PIC X.
       01  PV-E PIC Z9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDE" TO T1.
           MOVE "12345" TO T2.
           GO TO G1 G2 DEPENDING ON SEL.
           DISPLAY "GO-FELL".
       G1.
           DISPLAY "GO-1".
           GO TO G3.
       G2.
           DISPLAY "GO-2".
       G3.
           GO TO H1 H2 H3 DEPENDING ON SELB.
           DISPLAY "GOB-FELL".
       H1.
           DISPLAY "GOB-1".
           GO TO K0.
       H2.
           DISPLAY "GOB-2".
           GO TO K0.
       H3.
           DISPLAY "GOB-3".
       K0.
           SET IX1 TO 1.
           MOVE 0 TO VI.
           SEARCH E1 VARYING VI
               AT END DISPLAY "S1-END"
               WHEN E1 (IX1) = "C"
               MOVE VI TO VI-E
               DISPLAY "S1-HIT " VI-E
           END-SEARCH.
           SET IX1 TO 1.
           SET IXD TO IX1.
           SEARCH E1 VARYING IXD
               AT END DISPLAY "S2-END"
               WHEN E1 (IX1) = "D" CONTINUE
           END-SEARCH.
           SET IX1 TO 1.
           SET IX1 TO IXD.
           DISPLAY "S2-HIT " E1 (IX1).
           SET IX2 TO 4.
           SET N TO IX2.
           MOVE N TO N-E
           DISPLAY "SET-N " N-E.
           SET IXD2 TO IX2.
           SET IXD TO IXD2.
           SET IX2 TO 1.
           SET IX2 TO IXD.
           MOVE E2 (IX2) TO E2-E1
           DISPLAY "SET-IXD " E2-E1.
           MOVE 2 TO N.
           SET IX2 TO N.
           MOVE E2 (IX2) TO E2-E1
           DISPLAY "SET-IXN " E2-E1.
           PERFORM VARYING PV FROM 0.5 BY 0.5 UNTIL PV > 1.2
               MOVE PV TO PV-E
               DISPLAY "PV " PV-E
           END-PERFORM.
           EXIT PROGRAM.
       END PROGRAM PB212P8585.
      *>--- test
      *> id: pb5826_condition_without_variable_runs
      *> rules: [1985-SR-VI.6.22.3-3, 1985-SR-VI.6.3.1.1-p3, GR-8.8.4.2.1-13]
      *> accept: [85]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5826G1.
      *> kb/Work PB5826.  §1985:VI.6.3.1.1: "The relation condition must
      *> contain at least one reference to a variable", and
      *> §1985:VI.6.3.1.5: "Arithmetic-expression-1 must contain at
      *> least one reference to a variable" (cite.py OK on both).  Each
      *> condition below references no variable, so at --std 85 it is
      *> flagged by warning COBOL7609 (relation) or COBOL7610 (sign)
      *> (RelationLiteralOperandTests pins the warnings); like
      *> COBOL3146 at 2002 and later (docs/conformance/3/D-RELLITERAL.md)
      *> it is a warning, so the program compiles and each condition is
      *> evaluated as written by the arithmetic rules of §1985:VI.6.3.1:
      *>
      *> T1  1 + 1 = 2            true
      *> T2  3 IS POSITIVE        true
      *> T3  2 * 2 = 4            true
      *> T4  2 * 2 IS NOT ZERO    true
      *> T5  1 = 2                false
      *> T6  0 IS NEGATIVE        false
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P0.
           MOVE 123 TO TB.
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T1 END"
               WHEN 1 + 1 = 2 DISPLAY "T1 HIT".
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T2 END"
               WHEN 3 IS POSITIVE DISPLAY "T2 HIT".
           IF 2 * 2 = 4 DISPLAY "T3 HIT" ELSE DISPLAY "T3 MISS".
           IF 2 * 2 IS NOT ZERO DISPLAY "T4 HIT" ELSE DISPLAY "T4 MISS".
           IF 1 = 2 DISPLAY "T5 HIT" ELSE DISPLAY "T5 MISS".
           IF 0 IS NEGATIVE DISPLAY "T6 HIT" ELSE DISPLAY "T6 MISS".
           EXIT PROGRAM.
       END PROGRAM PB5826G1.
      *>--- test
      *> id: 1985-SR-VI_6_22_3-4
      *> rules: [1985-SR-VI.6.22.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.6.22.3 SR4 (THE SEARCH STATEMENT). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1965 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA PIC X(6) VALUE "1A2B3C".
       01 TBL REDEFINES TBL-DATA.
          05 ENT OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC 9.
             10 V PIC X.
       PROCEDURE DIVISION.
       P1.
           SEARCH ALL ENT AT END DISPLAY "NOT FOUND" WHEN V (IX) = "B"
                   DISPLAY V (IX).
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_22_3-4-relative-subscript
      *> rules: [1985-SR-VI.6.22.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5193 - §1985:VI.6.22.3 SR4 (THE SEARCH STATEMENT):
      *> "Each data-name-1, data-name-2 must be subscripted by the first
      *> index-name associated with identifier-1 along with other
      *> subscripts as required". K (IX + 1) is subscripted by IX, and
      *> the 1985 rule has no sentence against the relative subscript
      *> nor a subscript rule for a condition-name (both arrive with
      *> §2002:14.8.34.2 SR6 and SR7), so both searches must compile at
      *> 85. §1985:VI.6.22.4 GR4: "If all the conditions can be
      *> satisfied, the index indicates an occurrence that allows the
      *> conditions to be satisfied": K (IX + 1) = 2 holds only for
      *> IX = 1 (the keys are 1, 2, 3), so K (IX) displays 1. A
      *> compiler that refuses either WHEN fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4REL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-DATA PIC X(3) VALUE "123".
       01 TBL REDEFINES TBL-DATA.
          05 ENT OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC 9.
                88 C2 VALUE 2.
       01  K-E1 PIC X.
       PROCEDURE DIVISION.
       P1.
           SEARCH ALL ENT AT END
           DISPLAY "NOT FOUND"
               WHEN K (IX + 1) = 2
               MOVE K (IX) TO K-E1
               DISPLAY "DATA-NAME " K-E1.
           SEARCH ALL ENT AT END
           DISPLAY "NOT FOUND"
               WHEN C2 (IX + 1)
               MOVE K (IX) TO K-E1
               DISPLAY "CONDITION " K-E1.
           EXIT PROGRAM.
       END PROGRAM SR4REL85.
