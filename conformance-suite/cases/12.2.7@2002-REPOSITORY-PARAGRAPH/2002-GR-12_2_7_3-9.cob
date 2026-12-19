      *>--- conformance-case
      *> id: 2002-GR-12_2_7_3-9
      *> rules: [2002-GR-12.2.7.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.3 GR9 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR9: compiler shall use the information specified
      *> for interface-name-2 together with the external repository to
      *> determine the details of the interface that is to be used; what
      *> the text leaves to the implementor, which this test does not
      *> show: GR9: 'It is implementor-defined how the information in
      *> the interface specifier and the external repository are used to
      *> determine which interface is used.' Which interface I1 names is
      *> left open, and so is whether C1's BASE exists (SR6) (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-129); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      * INTERFACE I1 DECLARES ONE METHOD PROTOTYPE, GREET.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       END METHOD GREET.
       END INTERFACE I1.
      * MAIN PROGRAM NAMES I1 IN ITS REPOSITORY PARAGRAPH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE I1.
       PROCEDURE DIVISION.
           SET OBJ TO NULL.
           IF OBJ = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "NOT NULL"
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINP.
