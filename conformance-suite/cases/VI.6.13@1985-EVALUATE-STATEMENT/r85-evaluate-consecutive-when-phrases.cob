      *>--- conformance-case
      *> id: r85-evaluate-consecutive-when-phrases
      *> rules: [1985-GR-VI.6.13.4-3, 1985-GR-VI.6.13.4-2,
      *>    1985-GR-VI.6.13.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.13.4 GR3a: "If a WHEN phrase is selected, execution
      *> continues with the first imperative-statement-1 following the
      *> selected WHEN phrase."
      *> The phrases WHEN 1 and WHEN 2 have no statement of their own:
      *> for the values 1, 2 and 3 of N the statement behind WHEN 3 is
      *> executed, and not the one of a later phrase. For 4 and 5 the
      *> range 4 THRU 5 is selected, for 6 the phrase WHEN OTHER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85EVCW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       P1.
           PERFORM E1 VARYING N FROM 1 BY 1 UNTIL N > 6.
           STOP RUN.
       E1.
           EVALUATE N
               WHEN 1
               WHEN 2
               WHEN 3 DISPLAY "1 TO 3"
               WHEN 4 THRU 5 DISPLAY "4 TO 5"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
