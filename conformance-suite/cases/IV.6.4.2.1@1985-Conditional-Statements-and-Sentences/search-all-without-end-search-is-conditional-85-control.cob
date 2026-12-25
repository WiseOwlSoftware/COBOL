      *>--- conformance-case
      *> id: search-all-without-end-search-is-conditional-85-control
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> search-all-without-end-search-is-conditional-85: the same
      *> program without the violation. END-SEARCH ends the statement;
      *> the third element is Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLCOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "ABY".
           05  TE PIC X OCCURS 3 TIMES
               ASCENDING KEY IS TE INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               SEARCH ALL TE AT END DISPLAY "A"
                   WHEN TE (IX) = "Y" DISPLAY "Y"
               END-SEARCH
           END-PERFORM.
           STOP RUN.
