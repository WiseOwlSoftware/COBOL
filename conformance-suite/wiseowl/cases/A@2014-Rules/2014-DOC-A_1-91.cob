      *>--- conformance-case
      *> id: 2014-DOC-A_1-91
      *> rules: [2014-DOC-A.1-91]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 has 18 EC-level-2-IMP names, whose
      *> meaning is the implementor's. 2014-DOC-A.1-91: 17 are provided, and
      *> EC-SCREEN-IMP, of the screen module, is not. Each of the 17 can be
      *> raised, checked and handled: the declarative shows the name of the
      *> condition RAISE set, and RESUME goes on. A name that was not
      *> provided would be refused, or its line would be missing.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A191.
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
           RAISE EXCEPTION EC-ARGUMENT-IMP
           RAISE EXCEPTION EC-BOUND-IMP
           RAISE EXCEPTION EC-DATA-IMP
           RAISE EXCEPTION EC-FLOW-IMP
           RAISE EXCEPTION EC-I-O-IMP
           RAISE EXCEPTION EC-LOCALE-IMP
           RAISE EXCEPTION EC-OO-IMP
           RAISE EXCEPTION EC-ORDER-IMP
           RAISE EXCEPTION EC-OVERFLOW-IMP
           RAISE EXCEPTION EC-PROGRAM-IMP
           RAISE EXCEPTION EC-RAISING-IMP
           RAISE EXCEPTION EC-RANGE-IMP
           RAISE EXCEPTION EC-REPORT-IMP
           RAISE EXCEPTION EC-SIZE-IMP
           RAISE EXCEPTION EC-SORT-MERGE-IMP
           RAISE EXCEPTION EC-STORAGE-IMP
           RAISE EXCEPTION EC-VALIDATE-IMP
           DISPLAY "END"
           STOP RUN.
