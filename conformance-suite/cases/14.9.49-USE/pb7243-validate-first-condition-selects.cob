      *>--- conformance-case
      *> id: pb7243-validate-first-condition-selects
      *> rules: [GR-14.9.49.4-11, GR-14.9.50.4-6, 2014-GR-14.9.46.3-6,
      *>    2014-GR-14.9.45.3-11, 2002-GR-14.8.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.49.4 GR11 (§2002:14.8.45.3 GR11): "The
      *> exception condition that is used to determine which USE
      *> statement to select is the first one that occurs in the order
      *> of evaluation of the statement that causes the exception to
      *> exist." Stage five of VALIDATE (§2023:14.9.50.4 GR6e) sets
      *> EC-VALIDATE-FORMAT, EC-VALIDATE-CONTENT and
      *> EC-VALIDATE-RELATION to exist in that order, so one VALIDATE
      *> runs at most one declarative: the one the first condition
      *> raised selects, or none when no USE names it. A later
      *> condition is still raised: it is the last exception status
      *> when the statement ends (§2023:14.6.13.1.1), while
      *> EXCEPTION-STATUS in the declarative names the condition that
      *> caused it to run (§2023:14.6.13.1.1). (kb/Work PB7243)
      *> No USE names EC-VALIDATE-FORMAT.
      *> Run 1: QTY not numeric, KIND "C" and TAG "X": format, content
      *>   and relation; format is first and selects no declarative.
      *> Run 2: KIND "C" and TAG "X": content selects its declarative;
      *>   relation is raised after it and runs none.
      *> Run 3: TAG "X": relation selects its declarative.
      *> Run 4: valid: nothing is raised, and the last exception
      *>   status is still run 3's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7243U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  QTY       PIC 99.
           05  KIND      PIC X.
               88  VALUES "A" "B" ARE VALID.
           05  TAG       PIC X INVALID WHEN TAG = "X".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  USE CONTENT, EXCEPTION-STATUS "
               FUNCTION EXCEPTION-STATUS.
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  USE RELATION, EXCEPTION-STATUS "
               FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 format, content, relation"
           MOVE "XXCX" TO REC
           VALIDATE REC
           DISPLAY "  after: " FUNCTION EXCEPTION-STATUS
           DISPLAY "2 content, relation"
           MOVE "10CX" TO REC
           VALIDATE REC
           DISPLAY "  after: " FUNCTION EXCEPTION-STATUS
           DISPLAY "3 relation"
           MOVE "10AX" TO REC
           VALIDATE REC
           DISPLAY "  after: " FUNCTION EXCEPTION-STATUS
           DISPLAY "4 valid"
           MOVE "10AT" TO REC
           VALIDATE REC
           DISPLAY "  after: " FUNCTION EXCEPTION-STATUS
           STOP RUN.
