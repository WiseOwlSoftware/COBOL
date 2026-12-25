      *>--- conformance-case
      *> id: r85-search-next-sentence-inside-a-sentence
      *> rules: [1985-GR-VI.6.22.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.4 GR2b: when one of the conditions is satisfied,
      *> "control passes to the imperative statement associated with
      *> that condition, if present, or, if the NEXT SENTENCE phrase is
      *> associated with that condition, to the next executable
      *> sentence; the index-name remains set at the occurrence which
      *> caused the condition to be satisfied."
      *> The SEARCH statement stands in an IF statement, and a DISPLAY
      *> statement stands between the end of the IF statement and the
      *> period: it is not executed. E (3) is "2".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85SENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC X(4) VALUE "1A2B".
       01  TT REDEFINES T.
           05  E PIC X OCCURS 4 TIMES INDEXED BY IX.
               88  IS-TWO VALUE "2".
       01  NG.
           05  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 1.
           IF N = 3
               SEARCH E
                   AT END DISPLAY "AT END"
                   WHEN E (IX) = "2" NEXT SENTENCE
           ELSE DISPLAY "ELSE"
           END-IF
           DISPLAY "END OF THE IF STATEMENT".
           MOVE 0 TO N.
           SET N TO IX.
           DISPLAY "NEXT SENTENCE, IX = " NG.
           STOP RUN.
