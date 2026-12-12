*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1060-evaluate-address-identifier-85
*> rules: [SR-14.9.13.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1060 - an ADDRESS-IDENTIFIER as an EVALUATE selection subject and object (ISO/IEC 1989:2023
      *> 8.4.3.1.2 identifier Format 9; 14.9.13.3 SR7 a) is legal from COBOL-2002 (positive
      *> 2002/pb1060_address_identifier_evaluate_argument). The address-identifier is a 2002 introduction, so at
      *> --std 85 the ONE introduction gate (VersionConformancePass.VisitAddressIdentifier) names the edition
      *> (COBOL0900) - the EVALUATE surface reaches it through the same addressIdentifier rule as the relation
      *> operand, rather than failing to parse.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1060N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
       01 B PIC X.
       PROCEDURE DIVISION.
           EVALUATE ADDRESS OF A
             WHEN ADDRESS OF B DISPLAY "B"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb399-evaluate-pointer-object-class-mix
*> rules: [SR-14.9.13.3-7]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR7a: the selection objects "shall be valid operands for comparison to the
      *> corresponding operand in the set of selection subjects in accordance with 8.8.4.2, Simple relation
      *> conditions."  §2023:8.8.4.2.1 makes a relation over a class-pointer operand a
      *> message-tag-object-or-pointer-reference relation condition, and §2023:8.8.4.2.3 SR5 requires BOTH its
      *> operands to be "data items of class message-tag, object, or pointer".  A PIC X(3) object is not.
      *>
      *> ⛔ THE §2023:8.8.4.2 BAND USED TO LIVE IN ConditionBinder's RELATION ARM AND NOT AT THE ONE
      *> BoundRelational CHECKPOINT, so `IF WS-P = WS-X` was rejected and the identical pair written as an
      *> EVALUATE selection pair was not — it reached the BACKEND and failed as a raw C# compiler error,
      *> `CS1503: cannot convert from 'string' to 'ManagedPointer?'` (kb/Work PB399).  §2023:14.9.13.4 GR2 makes
      *> the pair a comparison "as if the corresponding relation condition were written", so it is owed
      *> every §2023:8.8.4.2 rule the written relation is owed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399EQPX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       01 WS-X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-P
               WHEN WS-X
                   DISPLAY "EQ-MATCHED"
               WHEN OTHER
                   DISPLAY "EQ-OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb398-evaluate-partial-condition-subject
*> rules: [SR-14.9.13.3-7, SR-14.9.13.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.13.3 SR10 + Table 15: the Partial-expression ROW is blank under the CONDITION column, and
      *> SR7 d) says the same thing in words - "Partial-expression-1 shall correspond to a selection subject
      *> that is an identifier, a literal, an arithmetic expression, or a boolean expression". A class-test
      *> selection subject is condition-1 (14.9.13.4 GR3 e)), so pairing it with `> 5` is an invalid
      *> combination. kb/Work PB398: until the partial forms parsed, this cell could not be reached at all -
      *> the row was a lookup no operand could classify into, and therefore an UNVERIFIED one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-X NUMERIC
               WHEN > 5   DISPLAY "GT5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb47-evaluate-table15-invalid-combination
*> rules: [SR-14.9.13.3-7, SR-14.9.13.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR10: "The permissible combinations of selection subject and selection object
      *> operands are indicated in Table 15, Combination of operands in the EVALUATE statement", and
      *> Table 15's caption is explicit — "a space indicates an invalid combination". Against a
      *> TRUE-or-FALSE selection subject the ONLY permissible objects are a condition, TRUE/FALSE, or ANY;
      *> the [NOT] identifier / literal / arithmetic-expression / range-expression rows are all blank.
      *>
      *> A SYNTAX RULE VIOLATION IS A COMPILE-TIME DIAGNOSTIC. This used to compile CLEAN and throw
      *> NotImplementedCobolFeatureException at RUN TIME (fix-queue PB47), whose text — "a COBOL feature
      *> that is not yet implemented was reached at run time" — was wrong twice over: the feature IS
      *> implemented, and the source is inadmissible. It was also COVERAGE-SHAPED: an invalid pairing on a
      *> WHEN branch that never executed never reported at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB47T15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-Z PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE TRUE
               WHEN W-Z
                   DISPLAY "MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb398-evaluate-partial-true-subject
*> rules: [SR-14.9.13.3-7, SR-14.9.13.3-8, SR-14.9.13.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.13.3 SR10 + Table 15: the Partial-expression ROW is blank under the TRUE-or-FALSE column.
      *> SR8's own rewrite says why - it makes the corresponding selection subject "treated as though it were
      *> specified by the word TRUE", which is only meaningful when the subject supplies the expression's
      *> missing leftmost operand; the word TRUE supplies none. The pair is refused at COMPILE time (SR10 is a
      *> syntax rule), never as the run-time fault kb/Work PB47 found for the other blank cells.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE TRUE
               WHEN > 5   DISPLAY "GT5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb6329-evaluate-sign-index-data-item-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1]
*> portable: unverified
*>---
      *> kb/Work PB6329, the sibling of pb6329-evaluate-sign-refmod-subject. `EVALUATE IDX WHEN POSITIVE` is
      *> `IDX IS POSITIVE` (14.9.13.3 SR8), whose operand is an arithmetic expression (8.8.4.7.3 SR1). An index data
      *> item (USAGE INDEX) is of class index (8.5.2.1 Table 2), and 13.18.60.3 SR10 lists the contexts it may be
      *> referenced in - a SEARCH or SET statement, a relation condition, an intrinsic function argument - with no
      *> arithmetic expression among them, so the written sign condition is refused (COBOL0844) and the partial form,
      *> which tested the item's storage category (numeric), compiled clean.
      *>   cite.py --check "§2023:8.8.4.7.3 SR1" "any single numeric data item described with a usage other than a standard floating-point usage" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE IDX
              WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb6329-evaluate-sign-index-name-multi-use-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1]
*> portable: unverified
*>---
      *> kb/Work PB6329 review R1-1, the multi-use twin of pb6329-evaluate-sign-index-name-subject: two sign arms make the subject a
      *> 14.9.13.4 GR3 intermediate, and the screen must still judge the index-name as written.
      *> `EVALUATE IX WHEN POSITIVE` is `IX IS POSITIVE` (14.9.13.3 SR8), whose operand is an arithmetic expression
      *> (8.8.4.7.3 SR1). An index-name may be specified only as a subscript, in the VARYING phrase of a PERFORM or
      *> SEARCH, in SET, or as an operand in a relation condition (13.18.38.3 SR7), none an arithmetic expression,
      *> so the written sign condition is refused (COBOL1637) and the partial form compiled clean.
      *>   cite.py --check "§2023:13.18.38.3 SR7" "Index-name-1 may be specified only in the following contexts" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 2
           EVALUATE IX
              WHEN POSITIVE DISPLAY "P"
              WHEN NEGATIVE DISPLAY "N"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb6329-evaluate-sign-index-name-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1]
*> portable: unverified
*>---
      *> kb/Work PB6329 review R1-1, the index-NAME sibling of pb6329-evaluate-sign-index-data-item-subject.
      *> `EVALUATE IX WHEN POSITIVE` is `IX IS POSITIVE` (14.9.13.3 SR8), whose operand is an arithmetic expression
      *> (8.8.4.7.3 SR1). An index-name may be specified only as a subscript, in the VARYING phrase of a PERFORM or
      *> SEARCH, in SET, or as an operand in a relation condition (13.18.38.3 SR7), none an arithmetic expression,
      *> so the written sign condition is refused (COBOL1637) and the partial form compiled clean.
      *>   cite.py --check "§2023:13.18.38.3 SR7" "Index-name-1 may be specified only in the following contexts" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 2
           EVALUATE IX
              WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb6329-evaluate-sign-refmod-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1]
*> portable: unverified
*>---
      *> kb/Work PB6329. A partial-expression selection object is treated as the conditional expression that results
      *> from preceding it by the selection subject (ISO 1989:2023 14.9.13.3 SR8; 2002 14.8.12.2 SR8; 2014 14.9.12.2 SR8),
      *> so `EVALUATE NUM(1:2) WHEN POSITIVE` is `NUM(1:2) IS POSITIVE`. The sign condition's operand is an arithmetic
      *> expression (2002 8.8.1; 2014 and 2023 8.8.4.1.6.2 / 8.8.4.7.3 SR1: "any single numeric data item ... or any form
      *> of arithmetic expression"), and an arithmetic expression is built from identifiers referencing a NUMERIC
      *> data item (8.8.1.1). A reference-modified item is class and category alphanumeric (8.4.3.3.4 GR6; 2002 and
      *> 2014 8.4.2.3.3 GR6), so the slice is no sign operand, and the written `IF NUM(1:2) IS POSITIVE` is refused
      *> (COBOL0844). The partial form compiled clean and decoded the two-character slice as a number. The
      *> 1985 text has no partial expression (COBOL0900 there, not this rule).
      *>   cite.py --check "§2023:8.4.3.3.4 GR6" "otherwise they are considered class and category alphanumeric" -> OK
      *>   cite.py --check "§2023:8.8.4.7.3 SR1" "any single numeric data item described with a usage other than a standard floating-point usage" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
      *>   cite.py --check "§2002:14.8.12.2 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
      *>   cite.py --check "§2014:14.9.12.2 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE NUM(1:2)
              WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb6329_evaluate_sign_numeric_subjects
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB6329, the control of pb6329-evaluate-sign-refmod-subject: the screen that refuses a reference-modified
      *> or index data item subject must still admit a numeric data item and an arithmetic expression, whether the
      *> subject is read once or by several WHEN phrases (ISO 1989:2023 14.9.13.3 SR8: a partial-expression is
      *> treated as the condition that results from preceding it by the subject; 8.8.4.7.3 SR1: the operand of a
      *> sign condition is "any single numeric data item ... or any form of arithmetic expression"; 8.8.4.7.4 GR1a
      *> gives the algebraic value test: "true if the value is greater than zero").
      *>   cite.py --check "§2023:8.8.4.7.3 SR1" "any single numeric data item described with a usage other than a standard floating-point usage" -> OK
      *> EXPECTED VALUES (N1 = -5, N2 = 0, N3 = 7), from the spec:
      *>   A  EVALUATE N1 (one use, first arm)      -5 IS POSITIVE false, -5 IS NEGATIVE true       -> A NEG
      *>   B  EVALUATE N2 (three uses, N2 = 0)      0 IS NEGATIVE false, IS POSITIVE false, IS ZERO true -> B ZERO
      *>   C  EVALUATE N1 + 10 (arithmetic subject) 5 IS POSITIVE true                              -> C POS
      *>   D  EVALUATE N3 WHEN NOT ZERO             7 IS NOT ZERO true                              -> D NOTZERO
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9 VALUE 0.
       01 N3 PIC S9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE N1
              WHEN POSITIVE DISPLAY "A POS"
              WHEN NEGATIVE DISPLAY "A NEG"
           END-EVALUATE
           EVALUATE N2
              WHEN NEGATIVE DISPLAY "B NEG"
              WHEN POSITIVE DISPLAY "B POS"
              WHEN ZERO DISPLAY "B ZERO"
           END-EVALUATE
           EVALUATE N1 + 10
              WHEN POSITIVE DISPLAY "C POS"
              WHEN OTHER DISPLAY "C OTHER"
           END-EVALUATE
           EVALUATE N3
              WHEN NOT ZERO DISPLAY "D NOTZERO"
              WHEN OTHER DISPLAY "D OTHER"
           END-EVALUATE
           GOBACK.
END PROGRAM PB6329NS.
*>--- test
*> id: pb399-evaluate-range-variable-length-group
*> rules: [SR-14.9.13.3-9]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR9: "Neither identifier-3 nor identifier-4 shall reference a variable-length
      *> group."  §2023:8.5.1.12.1 defines the term: "A variable-length group is a group item whose data
      *> description has at least one dynamic-length elementary item or dynamic-capacity table as a
      *> subordinate item."  Both ends here hold a `PIC X DYNAMIC LENGTH` member.
      *>
      *> ⛔ AN OCCURS DEPENDING ON GROUP IS NOT ONE — its size is its maximum — and the legal ODO-ended
      *> range is pinned by `conformance:cases/14.9.13-EVALUATE/pb399_evaluate_selection_set_shapes` leg ODO-RANGE.  kb/Work
      *> PB399's own repro had that premise backwards; a screen written from it would have rejected legal
      *> source and left the shape the rule names untouched.
      *> Measured before the screen: this program compiled clean and aborted at RUN TIME on "whole-group
      *> image of 'WS-G1' with a dynamic-length / dynamic-capacity member".
      *> The DYNAMIC LENGTH clause is a COBOL-2014 introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(5) VALUE "BBBBB".
       01 WS-G1.
          05 WS-G1-A PIC X(3) VALUE "AAA".
          05 WS-G1-D PIC X DYNAMIC LENGTH.
       01 WS-G2.
          05 WS-G2-A PIC X(3) VALUE "ZZZ".
          05 WS-G2-D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-S
               WHEN WS-G1 THRU WS-G2
                   DISPLAY "VLG-RANGE"
               WHEN OTHER
                   DISPLAY "VLG-OTHER"
           END-EVALUATE.
           STOP RUN.
