      *>--- conformance-case
      *> id: 2014-DOC-A_1-91-fatal
      *> rules: [2014-DOC-A.1-91]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> 2014-DOC-A.1-91: each of the 17 EC-level-2-IMP conditions
      *> provided is fatal (Table 14 leaves the category to the
      *> implementor). D14A191S raises each under PROPAGATE ON with no
      *> declarative: a fatal condition is propagated (§2014:14.6.12.1.2
      *> rule 3) and the declarative of the activator names it; after a
      *> nonfatal one (§2014:14.6.12.1.3) execution goes on in D14A191S
      *> and the line NOT FATAL appears.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A191M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       H-P.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MAIN-P.
           PERFORM 17 TIMES
               ADD 1 TO N
               CALL "D14A191S" USING N
           END-PERFORM
           DISPLAY "END"
           STOP RUN.
       END PROGRAM D14A191M.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A191S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 99.
       PROCEDURE DIVISION USING N.
       M1.
           EVALUATE N
           WHEN 1 RAISE EXCEPTION EC-ARGUMENT-IMP
           WHEN 2 RAISE EXCEPTION EC-BOUND-IMP
           WHEN 3 RAISE EXCEPTION EC-DATA-IMP
           WHEN 4 RAISE EXCEPTION EC-FLOW-IMP
           WHEN 5 RAISE EXCEPTION EC-I-O-IMP
           WHEN 6 RAISE EXCEPTION EC-LOCALE-IMP
           WHEN 7 RAISE EXCEPTION EC-OO-IMP
           WHEN 8 RAISE EXCEPTION EC-ORDER-IMP
           WHEN 9 RAISE EXCEPTION EC-OVERFLOW-IMP
           WHEN 10 RAISE EXCEPTION EC-PROGRAM-IMP
           WHEN 11 RAISE EXCEPTION EC-RAISING-IMP
           WHEN 12 RAISE EXCEPTION EC-RANGE-IMP
           WHEN 13 RAISE EXCEPTION EC-REPORT-IMP
           WHEN 14 RAISE EXCEPTION EC-SIZE-IMP
           WHEN 15 RAISE EXCEPTION EC-SORT-MERGE-IMP
           WHEN 16 RAISE EXCEPTION EC-STORAGE-IMP
           WHEN 17 RAISE EXCEPTION EC-VALIDATE-IMP
           END-EVALUATE
           DISPLAY "NOT FATAL " N
           GOBACK.
       END PROGRAM D14A191S.
