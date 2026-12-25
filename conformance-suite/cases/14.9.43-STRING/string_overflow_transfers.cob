      *>--- conformance-case
      *> id: string_overflow_transfers
      *> rules: [GR-14.9.43.4-8, 2014-GR-14.9.39.3-8,
      *>    2002-GR-14.8.39.3-8, FMT-14.9.43.2, GR-14.6.13.1.4-1,
      *>    2002-GR-14.5.12.1.3-1, 2014-GR-14.6.12.1.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> Fails if an overflow does not take the ON OVERFLOW phrase,
      *> takes NOT ON OVERFLOW, ends the run without a phrase, or sets
      *> no exception condition.
      *> §2023:14.9.43.4 GR8 (§2014:14.9.39.3 GR8, §2002:14.8.39.3 GR8):
      *> when the pointer exceeds the receiving item no further data is
      *> transferred and b) EC-OVERFLOW-STRING is set to exist.
      *> c) With ON OVERFLOW its statement gets control, then the end of
      *> the STRING, or the place a branch leads to. e) NOT ON OVERFLOW
      *> is ignored.
      *> d) Without the phrase execution goes on as for a nonfatal
      *> exception condition: the declarative when checking is enabled,
      *> and then the next statement in either case.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STROVTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       U-P.
           DISPLAY "USE " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       M SECTION.
       M-P.
           STRING "ABCDE" DELIMITED BY SIZE INTO S
               ON OVERFLOW
                   DISPLAY "PHRASE " FUNCTION EXCEPTION-STATUS
               NOT ON OVERFLOW
                   DISPLAY "NOT 1"
           END-STRING
           DISPLAY "END 1 " S
           STRING "FGHIJ" DELIMITED BY SIZE INTO S
               NOT ON OVERFLOW DISPLAY "NOT 2"
           END-STRING
           DISPLAY "END 2 " S
           STRING "KLMNO" DELIMITED BY SIZE INTO S
               ON OVERFLOW GO TO BRANCH-P
           END-STRING
           DISPLAY "END 3 " S.
       BRANCH-P.
           DISPLAY "BRANCH " S.
       >>TURN EC-OVERFLOW-STRING CHECKING OFF
       LAST-P.
           STRING "PQRST" DELIMITED BY SIZE INTO S
           DISPLAY "END 4 " S
           STOP RUN.
