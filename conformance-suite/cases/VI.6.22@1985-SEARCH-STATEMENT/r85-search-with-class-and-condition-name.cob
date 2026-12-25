      *>--- conformance-case
      *> id: r85-search-with-class-and-condition-name
      *> rules: [1985-SR-VI.6.22.3-3, 1985-GR-VI.6.22.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.3 SR3: "In format 1, condition-1 may be any
      *> conditional expression."
      *> In "1A2B" the second occurrence is the first alphabetic one,
      *> IS-TWO is true for the third, and the fourth is the first
      *> alphabetic one that is not "A": a class condition, a
      *> condition-name condition and a complex condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85SECC.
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
           SEARCH E AT END DISPLAY "AT END"
               WHEN E (IX) IS ALPHABETIC PERFORM SHOW-IX.
           SET IX TO 1.
           SEARCH E AT END DISPLAY "AT END"
               WHEN IS-TWO (IX) PERFORM SHOW-IX.
           SET IX TO 1.
           SEARCH E AT END DISPLAY "AT END"
               WHEN E (IX) IS ALPHABETIC AND NOT E (IX) = "A"
                   PERFORM SHOW-IX.
           STOP RUN.
       SHOW-IX.
           SET N TO IX.
           DISPLAY NG.
