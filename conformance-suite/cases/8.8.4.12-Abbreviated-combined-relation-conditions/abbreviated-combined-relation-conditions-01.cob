      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5861-not-not-relational-operator-2023
      *> rules: [FMT-8.8.4.12.2, GR-8.8.4.12.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5861. The 2014 and 2023 general formats
      *> (§2023:8.8.4.12.2) admit before object-1 one of NOT, a
      *> simple-relational-operator or an extended-relational-operator,
      *> and NOT < is an extended one
      *> (§2023:8.7.5.1, "IS NOT LESS THAN"); the GR1 note says "NOT
      *> cannot immediately precede an extended-relational operator"
      *> (§2023:8.8.4.12.4 GR1). So NOT NOT < C is in no format: the
      *> specific COBOL0902 its sibling NOT IS NOT < C draws, construct
      *> abbreviated-not-logical-removed-2002. At 85 it is the logical
      *> NOT of A NOT < C (§1985:VI.6.3.3 GRL2.2), witnessed by
      *> cases/VI.6.3@1985-CONDITIONAL-EXPRESSIONS/
      *> pb5861_not_not_relation_sweep_85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5861B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 3.
       01  B PIC 9 VALUE 1.
       01  C PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A > B AND NOT NOT < C DISPLAY "X"
           ELSE DISPLAY "Y".
           STOP RUN.
      *>--- test
      *> id: pb1390_abbreviated_tail_and_or
      *> rules: [SR-8.8.4.12.1-1, SR-8.8.4.12.1-2, GR-8.8.4.12.4-1, FMT-8.8.4.12.2, 1985-SR-VI.6.3.3-1]
      *> accept: [85]
      *>---
      *> ISO §2023:8.8.4.12 ABBREVIATED COMBINED RELATION CONDITIONS with an abbreviated relation after OR that the
      *> sequence then CONTINUES with AND (kb/Work PB1390). §2023:8.8.4.12.1: "any relation condition except the first
      *> may be abbreviated"; §2023:8.8.4.12.2 repeats ONE group {AND|OR} {NOT|relational-operator} object-1 with any
      *> connective in any position. Each case runs the abbreviated form over all 81 tuples of A..D in 1..3 and
      *> counts (a) the TRUE tuples and (b) the tuples where it disagrees with the §2023:8.8.4.12.4 GR1 expansion
      *> ("as if the last preceding stated subject were inserted in place of the omitted subject, and the last
      *> stated relational operator ... in place of the omitted relational operator"). The TRUE counts were
      *> computed from the expansions, never read off a run; every disagreement count must be 0.
      *>   E1 A = B OR < C AND D        = (A=B) OR ((A<C) AND (A<D))       -- bare object after an OR-led
      *>                                  abbreviated relation (was COBOL0001 "unexpected D")
      *>   E2 ... AND NOT D             = ... AND NOT (A<D)
      *>   E3 A = B OR < D AND C = 1    = (A=B) OR ((A<D) AND (C=1))       -- GR1 termination: the stated
      *>                                  relation C = 1 ends the insertion
      *>   E4, E5 two of the GR1 NOTE examples (a > b AND NOT < c OR d; NOT (a NOT > b AND c AND NOT d))
      *>   E6 A > B OR < C AND < D OR = C;  E7 A = B OR = C AND D AND NOT = B
      *> Each walk nests four inline PERFORM VARYINGs, the COBOL-85 form: an inline PERFORM's AFTER phrase is a
      *> COBOL-2002 relaxation (2002 Annex F.2 item 91, kb/Work PB4305).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W68ABT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       01 C PIC 9.
       01 D PIC 9.
       01 N-TRUE PIC 99.
       01 N-BAD  PIC 99.
       01  N-TRUE-E PIC Z9.
       01  N-BAD-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                A = B OR < C AND D
                ADD 1 TO N-TRUE
                IF NOT (
                  (A = B) OR ((A < C) AND (A < D))
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  (A = B) OR ((A < C) AND (A < D))
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E1 " N-TRUE-E " " N-BAD-E
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                A = B OR < C AND NOT D
                ADD 1 TO N-TRUE
                IF NOT (
                  (A = B) OR ((A < C) AND NOT (A < D))
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  (A = B) OR ((A < C) AND NOT (A < D))
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E2 " N-TRUE-E " " N-BAD-E
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                A = B OR < D AND C = 1
                ADD 1 TO N-TRUE
                IF NOT (
                  (A = B) OR ((A < D) AND (C = 1))
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  (A = B) OR ((A < D) AND (C = 1))
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E3 " N-TRUE-E " " N-BAD-E
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                A > B AND NOT < C OR D
                ADD 1 TO N-TRUE
                IF NOT (
                  ((A > B) AND (A NOT < C)) OR (A NOT < D)
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  ((A > B) AND (A NOT < C)) OR (A NOT < D)
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E4 " N-TRUE-E " " N-BAD-E
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                NOT (A NOT > B AND C AND NOT D)
                ADD 1 TO N-TRUE
                IF NOT (
                  NOT (((A NOT > B) AND (A NOT > C)) AND (NOT (A NOT >
                  D)))
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  NOT (((A NOT > B) AND (A NOT > C)) AND (NOT (A NOT >
                  D)))
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E5 " N-TRUE-E " " N-BAD-E
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                A > B OR < C AND < D OR = C
                ADD 1 TO N-TRUE
                IF NOT (
                  (A > B) OR ((A < C) AND (A < D)) OR (A = C)
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  (A > B) OR ((A < C) AND (A < D)) OR (A = C)
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E6 " N-TRUE-E " " N-BAD-E
           MOVE 0 TO N-TRUE N-BAD
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
            PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
            PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
             IF
                A = B OR = C AND D AND NOT = B
                ADD 1 TO N-TRUE
                IF NOT (
                  (A = B) OR ((A = C) AND (A = D) AND (A NOT = B))
                   ) ADD 1 TO N-BAD END-IF
             ELSE
                IF
                  (A = B) OR ((A = C) AND (A = D) AND (A NOT = B))
                   ADD 1 TO N-BAD END-IF
             END-IF
           END-PERFORM
           END-PERFORM
           END-PERFORM
           END-PERFORM
           MOVE N-TRUE TO N-TRUE-E
           MOVE N-BAD TO N-BAD-E
           DISPLAY "E7 " N-TRUE-E " " N-BAD-E
           EXIT PROGRAM.
       END PROGRAM W68ABT.
      *>--- test
      *> id: pb6330-abbrev-after-boolean-function-relation
      *> rules: [SR-8.8.4.12.3-1]
      *>---
      *> §2023:8.8.4.12.3 SR1: "Relation-condition-1 shall not be a
      *> boolean relation condition." §2023:8.8.4.2.1: "A relation
      *> condition involving operands of class boolean is a boolean
      *> relation condition". BOOLEAN-OF-INTEGER returns a boolean
      *> value (§2023:15.13.1), so the relation on lines 19-20 is a
      *> boolean relation and the abbreviation OR = on line 21 is
      *> refused (COBOL2723). It fails when the abbreviation is
      *> accepted: the binder asked its own operand classifier, which
      *> had no arm for a function result, and the relation was not
      *> taken for a boolean one (kb/Work PB6330).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6330A.
       PROCEDURE DIVISION.
           IF FUNCTION BOOLEAN-OF-INTEGER(1, 1)
              = FUNCTION BOOLEAN-OF-INTEGER(0, 1)
              OR = FUNCTION BOOLEAN-OF-INTEGER(1, 1)
              DISPLAY "T" END-IF.
           STOP RUN.
