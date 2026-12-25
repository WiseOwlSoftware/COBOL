      *>--- conformance-case
      *> id: suite02_sort_record_range_without_optional_words
      *> rules: [FMT-13.4.6.2, 2014-FMT-13.4.5.1, 2002-FMT-13.3.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.2 (§2014:13.4.5.1 and §2002:13.3.5.1 the same):
      *> in RECORD CONTAINS integer-4 TO integer-5 CHARACTERS of a
      *> sort-merge file description entry, CONTAINS and CHARACTERS are
      *> optional words. The two records released, of 2 and of 4
      *> characters, are returned in the order of their keys. Fails if
      *> the clause without the two words is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BSDR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "R7BSDR.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  S RECORD 2 TO 4.
       01  SHORT-R.
           05  SHORT-K PIC 9.
           05  SHORT-T PIC X.
       01  LONG-R.
           05  LONG-K PIC 9.
           05  LONG-T PIC X(3).
       WORKING-STORAGE SECTION.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S ON ASCENDING KEY SHORT-K
               INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE "2bcd" TO LONG-R
           RELEASE LONG-R
           MOVE "1a" TO SHORT-R
           RELEASE SHORT-R.
       OUT-P.
           PERFORM UNTIL AT-END = "Y"
               RETURN S AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF SHORT-K = 1 DISPLAY SHORT-R
                       ELSE DISPLAY LONG-R END-IF
               END-RETURN
           END-PERFORM.
