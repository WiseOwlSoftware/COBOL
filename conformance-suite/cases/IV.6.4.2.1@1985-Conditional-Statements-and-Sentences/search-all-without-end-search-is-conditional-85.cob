      *>--- conformance-case
      *> id: search-all-without-end-search-is-conditional-85
      *> rules: [1985-GR-IV.6.4.2.1.1-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows the statement and its place"}
      *> control: search-all-without-end-search-is-conditional-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.6.4.2.1.1 GR1: "An EVALUATE, IF, SEARCH, or RETURN
      *> statement." is a conditional statement, and SEARCH ALL is
      *> format 2 of SEARCH. An imperative statement "is a conditional
      *> statement that is delimited by its explicit scope terminator"
      *> (§1985:IV.6.4.2.3.1), and in an in-line PERFORM only
      *> imperative-statement-1 may stand (§1985:VI.6.21.2). The marked
      *> statement has no END-SEARCH.
      *> Fails if the serial SEARCH alone is taken for a conditional
      *> statement.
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
<<             SEARCH ALL TE AT END DISPLAY "A"
                   WHEN TE (IX) = "Y" DISPLAY "Y"
           END-PERFORM.
           STOP RUN.
