      *>--- conformance-case
      *> id: locale_and_order_table_of_a_national_literal
      *> rules: [2002-SR-12.2.6.2-10, 2014-SR-12.3.6.2-10,
      *>    SR-12.3.7.3-10, GR-A.3-25]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR10: "Literal-4 and literal-9 shall be
      *> alphanumeric or national literals." LA and the table of
      *> NATLITOA have the alphanumeric literal, LN and the table of
      *> NATLITLO the national one, which the harness promises are of
      *> one locale and of one table (a paragraph has one ORDER TABLE
      *> clause at most, so there are two programs). LN gives the date
      *> of LA and not that of L2, and STANDARD-COMPARE gives one
      *> answer in the two programs. The texts and the order are the
      *> implementor's and are not shown. The refusals of the
      *> other classes are locale_clause_numeric_literal,
      *> locale_clause_boolean_literal and the two of ORDER TABLE.
      *> Fails if a national literal is refused in either clause, as a
      *> boolean one is, or if the national literal of LOCALE is
      *> ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLITLO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE
           LOCALE LN IS SUITE-LOCALE-NATIONAL
           LOCALE L2 IS SUITE-OTHER-LC-TIME
           ORDER TABLE OT IS SUITE-ORDER-TABLE-NATIONAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC X(40).
       01 DN PIC X(40).
       01 D2 PIC X(40).
       01 F PIC X(3) VALUE "abc".
       01 G PIC X(3) VALUE "ABD".
       01 RA PIC X.
       01 RN PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE ("20021231") TO D2
           MOVE FUNCTION LOCALE-DATE ("20021231" LA) TO DA
           MOVE FUNCTION LOCALE-DATE ("20021231" LN) TO DN
           IF DN = DA AND DN NOT = D2 DISPLAY "ONE LOCALE"
           ELSE DISPLAY "ANOTHER LOCALE" END-IF
           CALL "NATLITOA" USING F G RA
           MOVE FUNCTION STANDARD-COMPARE (F G OT) TO RN
           IF RA = RN DISPLAY "ONE TABLE"
           ELSE DISPLAY "ANOTHER TABLE" END-IF
           STOP RUN.
       END PROGRAM NATLITLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLITOA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT IS SUITE-ORDER-TABLE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X(3).
       01 G PIC X(3).
       01 RA PIC X.
       PROCEDURE DIVISION USING F G RA.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE (F G OT) TO RA
           GOBACK.
       END PROGRAM NATLITOA.
