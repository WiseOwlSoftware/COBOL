      *>--- conformance-case
      *> id: search_next_sentence_past_the_statement
      *> rules: [GR-14.9.37.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Fails if NEXT SENTENCE of a WHEN phrase goes on after the
      *> SEARCH statement or after the IF that holds it.
      *> §2023:14.9.37.4 GR1 a): "if the WHEN phrase contains the NEXT
      *> SENTENCE phrase, control is transferred to an implicit CONTINUE
      *> statement immediately preceding the next separator period".
      *> The period stands after DISPLAY "SAME SENTENCE", so that
      *> statement is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRNXSEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "123".
          05 E PIC 9 OCCURS 3 TIMES INDEXED BY I.
       01 GO-ON PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       M-P.
           SET I TO 1
           IF GO-ON = 1
               SEARCH E
                   AT END DISPLAY "AT END"
                   WHEN E (I) = 2 NEXT SENTENCE
           ELSE
               DISPLAY "ELSE"
           END-IF
           DISPLAY "SAME SENTENCE".
           DISPLAY "NEXT SENTENCE".
           STOP RUN.
