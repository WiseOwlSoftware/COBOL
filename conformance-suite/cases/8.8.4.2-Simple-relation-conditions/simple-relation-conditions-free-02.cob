*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3691-relation-integer-function-national
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: the national form - an INTEGER function against an item of class national (8.8.4.2.5 names
      *> "alphanumeric or national"). National data is COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       01 U PIC N(4) VALUE N"0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION INTEGER(N) = U DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
*>--- test
*> id: pb3691-relation-literal-integer-function
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: the same pair in the other operand order - the rule is symmetric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF "0007" = FUNCTION INTEGER(N) DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
*>--- test
*> id: pb3691-relation-numeric-function-item
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: FUNCTION MAX(N 3), a numeric function (15.2 4)) whose value is integral here, against the
      *> alphanumeric item X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X = FUNCTION MAX(N 3) DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           STOP RUN.
*>--- test
*> id: pb3691-search-when-integer-function
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national." A numeric, integer or index FUNCTION-IDENTIFIER is neither: it is not a
      *> literal (8.4.3.2.1: it "references the unique data item that results from the evaluation of a function"),
      *> and 15.2 4), 5) and 6) state no usage for the item such a function returns, so it is not "of usage display
      *> or national" (docs/CONFORMANCE.md D-FNUSE; kb/Work PB3691, owner 2026-10-25: "Refuse it per the spec").
      *> The pair has no defined comparison (COBOL2532, as for a USAGE COMP item). Before kb/Work PB3691 it
      *> compiled clean and compared the function's literal-form text: N = 7 against "0007" answered not equal,
      *> where the same relation on the USAGE DISPLAY item N answers equal.
      *> Shape: a SEARCH WHEN condition comparing an alphanumeric table element with an INTEGER function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691R6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 X PIC X(4) VALUE "0007".
       01 T.
          05 TE PIC X(4) OCCURS 3 INDEXED BY TI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET TI TO 1
           SEARCH TE
               AT END DISPLAY "END"
               WHEN TE(TI) = FUNCTION INTEGER(N) DISPLAY "WHEN"
           END-SEARCH
           STOP RUN.
*>--- test
*> id: pb3691_relation_national_function_controls
*> rules: [GR-8.8.4.2.1-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3691 - THE NATIONAL-FORM CONTROL for pb3691-relation-integer-function-national.
      *> ISO 8.8.4.2.5: "The numeric integer operand shall be an integer literal or an integer numeric data item of
      *> usage display or national. The other operand may be a literal or data item of class alphanumeric or
      *> national." A NATIONAL function (15.2 3): "an implicit usage national") is a data item of class national, the
      *> "other operand", and an integer item of usage national is the numeric integer operand.
      *>
      *> 01 FUNCTION NATIONAL-OF(S) = U    items 3/5: both class national, "abcd" = "abcd"          EQ
      *> 02 NU = FUNCTION NATIONAL-OF(X)   item 6: the integer national item NU (PIC 9(4), value 7) is moved to a
      *>                                   national item of 4 positions, "0007" = "0007"             EQ
      *> 03 NU = U                         item 6: "0007" against "abcd"                              NE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3691-NATIONAL-CONTROLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(4) VALUE "abcd".
       01 X PIC X(4) VALUE "0007".
       01 U PIC N(4) VALUE N"abcd".
       01 NU PIC 9(4) USAGE NATIONAL VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION NATIONAL-OF(S) = U DISPLAY "01 EQ" ELSE DISPLAY "01 NE" END-IF
           IF NU = FUNCTION NATIONAL-OF(X) DISPLAY "02 EQ" ELSE DISPLAY "02 NE" END-IF
           IF NU = U DISPLAY "03 EQ" ELSE DISPLAY "03 NE" END-IF
           GOBACK.
END PROGRAM PB3691-NATIONAL-CONTROLS.
*>--- test
*> id: pb4765-alphanumeric-paren-counter
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
      *> kb/Work PB4765: 8.8.4.2.5 admits a numeric operand opposite an alphanumeric one only as "an integer literal or an
      *> integer numeric data item of usage display or national". (LINAGE-COUNTER) is an arithmetic expression enclosed in
      *> parentheses (8.8.1.1), so it is neither, while LINAGE-COUNTER written sole is the usage-display integer item.
      *>   cite.py --check 8.8.4.2.5 "The numeric integer operand shall be" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG4765C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "n4765c.tmp"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PRT LINAGE IS 66 LINES.
       01 PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "00".
       PROCEDURE DIVISION.
           IF A = (LINAGE-COUNTER)
               DISPLAY "EQ"
           END-IF
           STOP RUN.
*>--- test
*> id: pb6488-s2-rel-numeric-2002
*> rules: [GR-8.8.4.2.1-6]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb1468-relation-numeric-not-integer, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO 8.8.4.2.1 defines a numeric operand against an alphanumeric one only as item 6, "Two operands where
      *> one is a numeric integer and the other is class alphanumeric or national", and 8.8.4.2.5: "The numeric
      *> integer operand shall be an integer literal or an integer numeric data item of usage display or
      *> national." NB is USAGE COMP, so the pair has no defined comparison (COBOL2532); before kb/Work PB1468
      *> it compiled clean and ran as a character comparison of NB's text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2RELNUMERIC2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NB PIC 9(4) COMP VALUE 12.
       01 XA PIC X(4) VALUE "0012".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NB = XA DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
*>--- test
*> id: pb1468-relation-index-pair
*> rules: [GR-8.8.4.2.1-8, GR-8.8.4.2.13-2]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.13: "Relation tests may be made only between 1) two index-names ... 2) an index-name and a
      *> numeric data item or numeric literal ... 3) an index data item and an index-name or another index data
      *> item." An index-name against an alphanumeric item is none of the three (COBOL2533); before kb/Work
      *> PB1468 it compiled clean and aborted the run unit ("computed expression in a string context").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1468-INDEX-PAIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC X(4) OCCURS 5 INDEXED BY I1.
       01 XA PIC X VALUE "3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I1 TO 3.
           IF I1 = XA DISPLAY "Y" ELSE DISPLAY "N" END-IF
           STOP RUN.
*>--- test
*> id: message-tag-relation
*> rules: [GR-8.8.4.2.1-9, GR-8.4.3.10.4-4, FMT-8.8.4.2.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 - the message-tag relation condition (ISO 8.8.4.2.2 Format 3 over operands of class
      *> message-tag). 8.8.4.2.1 item 9 lists the comparison "Two operands of class message-tag" (cite.py --check
      *> 8.8.4.2.1 OK, item 9); 8.8.4.2.14: "The operands are equal if they reference the same message requestor
      *> or message server of the same name or one is NULL and the other is NULL." (cite.py --check 8.8.4.2.14 OK.)
      *> 8.4.3.10.4 GR4: "When associated with a message-tag, the predefined content NULL references a data item
      *> of category message-tag that contains the null content" (cite.py --check 8.4.3.10.4 OK, 4)), and
      *> 8.4.3.10.3 SR1 b) admits NULL "in a message-tag relation condition".
      *> Only NULL contents can be built by a program, so: a tag is equal to NULL after INITIALIZE (the null
      *> content, 13.18.63.4 GR4 / 14.9.20.4 GR4), two NULL tags are equal, NOT EQUAL and <> are their negations,
      *> and two strongly-typed groups of one type whose tags are both NULL compare equal (8.8.4.2.12 compares the
      *> elementary items in turn; 8.8.4.2.3 SR4 allows only equality for a group that contains a message-tag).
      *> The unequal case needs a live party and is part of the exchange tests (DESIGN-message-control.md 7.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TGA PIC X(3).
          05 TGT USAGE MESSAGE-TAG.
       01 G1 TYPE TG.
       01 G2 TYPE TG.
       01 T1 USAGE MESSAGE-TAG.
       01 T2 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE T1
           IF T1 = NULL DISPLAY "1 T1 = NULL" END-IF
           IF NULL = T1 DISPLAY "2 NULL = T1" END-IF
           IF T1 = T2 DISPLAY "3 T1 = T2" END-IF
           IF T1 NOT = NULL DISPLAY "4 WRONG" ELSE DISPLAY "4 T1 NOT = NULL IS FALSE" END-IF
           IF T1 <> T2 DISPLAY "5 WRONG" ELSE DISPLAY "5 T1 <> T2 IS FALSE" END-IF
           IF T1 IS NOT EQUAL TO T2 DISPLAY "6 WRONG" ELSE DISPLAY "6 NOT EQUAL IS FALSE" END-IF
           INITIALIZE G1 G2
           IF G1 = G2 DISPLAY "7 G1 = G2" END-IF
           IF G1 NOT = G2 DISPLAY "8 WRONG" ELSE DISPLAY "8 G1 NOT = G2 IS FALSE" END-IF
           GOBACK.
       END PROGRAM MSGTAGREL.
*>--- test
*> id: message-tag-refused-relation-ordering
*> rules: [GR-8.8.4.2.1-9, SR-8.8.4.2.3-5]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 8.8.4.2.2 Format 3 (message-tag-object-or-pointer-reference) prints only the equality operators, so
      *> an ordering relation over message tags is a format violation; 8.8.4.2.14: "An operand of class message-
      *> tag may be compared with another operand of class message-tag" for equality only.
      *> The relation T > NULL is refused.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDRELATIONORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF T > NULL DISPLAY "X" END-IF
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDRELATIONORDER.
*>--- test
*> id: strong-group-heterogeneous-compare
*> rules: [SR-8.8.4.2.3-1]
*> portable: unverified
*>---
      *> ISO 8.8.4.2.3 SR1: if either relation operand is a strongly-typed group, both operands shall be of
      *> the SAME type (8.5.3.3). Two records of DIFFERENT strong types in an equality relation are rejected
      *> at every edition that has the TYPEDEF family: COBOL1533 (strong-compare-mismatch), fired at the
      *> ONE CheckedRelational chokepoint (so EVALUATE / PERFORM UNTIL / SEARCH WHEN inherit the same gate).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRONG-HET-CMP-P10TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 PAIR-T TYPEDEF STRONG.
          05 QA PIC 9(3).
          05 QB PIC 9(3).
       01 P1 TYPE POINT-T.
       01 Q1 TYPE PAIR-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF P1 = Q1
               DISPLAY "EQ"
           END-IF.
           STOP RUN.
*>--- test
*> id: l1c32-relation-boolean-literal
*> rules: [SR-8.8.4.2.3-3]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.2.3 SR3 — a boolean literal in a general relation condition
      *>
      *> THE RULE. §2023:8.8.4.2.3 FORMAT 1: "3) All literals shall be of class alphanumeric,
      *> national, or numeric."
      *>   cite.py: OK  §2023:8.8.4.2.3 SR3  (Syntax rules)
      *> X1 is class alphanumeric, so `X1 = B"1"` is not a Format 2 (boolean) relation,
      *> whose operands are boolean-expressions; it can only be Format 1, where the boolean
      *> literal B"1" violates SR3. Nothing else in the program is illegal. Boolean
      *> literals exist from ISO/IEC 1989:2002, so the program is rejected from 2002 on.
      *> .err stops before the message's parenthesised citation, which names
      *> §2023:8.8.4.2.3 SR2/SR3 (Format 1's syntax rules).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1           PIC X VALUE "1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X1 = B"1" DISPLAY "EQ" END-IF.
           STOP RUN.
