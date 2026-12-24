      *>--- conformance-case
      *> id: suite14_intermediate_rounding_prohibited
      *> rules: [GR-11.9.11.2-3, 2014-GR-11.9.9.2-4, 2014-DOC-A.3-5,
      *>    DOC-A.3-10]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-10, A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:11.9.9.2 GR4d: "the EC-SIZE-TRUNCATION exception
      *> condition is set to exist and the results of the operation are
      *> undefined"
      *> 1 / 8 is exact and is stored. 1 / 3 cannot be represented
      *> exactly in the standard-decimal intermediate form, so with
      *> PROHIBITED the fatal condition EC-SIZE-TRUNCATION exists, its
      *> declarative runs and the run unit ends. Under every other
      *> phrase the quotient is rounded and AFTER is displayed.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1FIFHRB.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 1.
       01 B PIC 99 VALUE 8.
       01 R PIC 9V999.
       01 E PIC 9.999.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION
           EC-SIZE-TRUNCATION.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE R = A / B
           MOVE R TO E
           DISPLAY E
           MOVE 3 TO B
           COMPUTE R = A / B
           DISPLAY "AFTER"
           STOP RUN.
