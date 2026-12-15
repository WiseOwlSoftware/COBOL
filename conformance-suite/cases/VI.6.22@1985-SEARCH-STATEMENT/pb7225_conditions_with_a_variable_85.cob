      *>--- conformance-case
      *> id: pb7225_conditions_with_a_variable_85
      *> rules: [1985-SR-VI.6.22.3-3, 1985-SR-VI.6.3.1.1-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7225A.
      *> §1985:VI.6.22.3 SR3: "In format 1, condition-1 may be any
      *> conditional expression."  §1985:VI.6.3.1.1: "The relation
      *> condition must contain at least one reference to a variable",
      *> and §1985:VI.6.3.1.5: "Arithmetic-expression-1 must contain at
      *> least one reference to a variable".  Every relation and sign
      *> condition below names a data item, as the rules require; the
      *> table is 1 2 3.  §1985:VI.6.22.4 GR2: "If format 1 of the
      *> SEARCH statement is used, a serial type of search operation
      *> takes place, starting with the current index setting."
      *>
      *> T1  WHEN TE (IX) + 1 = 2        occurrence 1: 1 + 1 = 2 true
      *> T2  WHEN TE (IX) IS POSITIVE    occurrence 1: 1 > 0 true
      *> T3  WHEN TE (IX) > 1            occurrence 1 false, 2 true:
      *>                                 the index is 2
      *> T4  WHEN NOT TE (IX) < 3 AND TE (IX) = 3
      *>                                 occurrences 1 and 2 false, 3
      *>                                 true: the index is 3
      *> T5  WHEN TE (IX) = 9            no occurrence: AT END
      *> T6  IF N2 * N2 = 4              true
      *> T7  IF N2 * N2 IS NOT ZERO      true
      *> T8  IF N1 = N2                  1 = 2 false
      *> T9  IF N0 IS NEGATIVE           0 is not less than zero: false
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC 9 OCCURS 3 TIMES INDEXED BY IX.
       01  N0 PIC 9 VALUE 0.
       01  N1 PIC 9 VALUE 1.
       01  N2 PIC 9 VALUE 2.
       01  POS PIC 9.
       01  POS-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           MOVE "123" TO TB.
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T1 END"
               WHEN TE (IX) + 1 = 2 DISPLAY "T1 HIT".
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T2 END"
               WHEN TE (IX) IS POSITIVE DISPLAY "T2 HIT".
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T3 END"
               WHEN TE (IX) > 1
                   SET POS TO IX
                   MOVE POS TO POS-E
                   DISPLAY "T3 HIT " POS-E.
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T4 END"
               WHEN NOT TE (IX) < 3 AND TE (IX) = 3
                   SET POS TO IX
                   MOVE POS TO POS-E
                   DISPLAY "T4 HIT " POS-E.
           SET IX TO 1.
           SEARCH TE AT END DISPLAY "T5 END"
               WHEN TE (IX) = 9 DISPLAY "T5 HIT".
           IF N2 * N2 = 4 DISPLAY "T6 HIT" ELSE DISPLAY "T6 MISS".
           IF N2 * N2 IS NOT ZERO DISPLAY "T7 HIT"
               ELSE DISPLAY "T7 MISS".
           IF N1 = N2 DISPLAY "T8 HIT" ELSE DISPLAY "T8 MISS".
           IF N0 IS NEGATIVE DISPLAY "T9 HIT" ELSE DISPLAY "T9 MISS".
           STOP RUN.
