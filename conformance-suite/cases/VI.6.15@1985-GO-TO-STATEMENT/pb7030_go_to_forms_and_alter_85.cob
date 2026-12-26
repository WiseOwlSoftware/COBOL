      *>--- conformance-case
      *> id: pb7030_go_to_forms_and_alter_85
      *> rules: [1985-SR-VI.6.15.3-1, 1985-SR-VI.6.15.3-2,
      *>     1985-SR-VI.6.15.3-3, 1985-FMT-VI.6.15.2,
      *>    1985-SR-VI.6.7.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.15.3 SR1 - the DEPENDING identifier is a numeric
      *> elementary integer (N, PIC 9). §1985:VI.6.15.4 GR3 - with N =
      *> 2 control goes to the second procedure-name (L1 P-B); with N
      *> outside 1 to 3 control passes to the next statement in the
      *> normal sequence (L2).
      *> §1985:VI.6.15.2 - the word TO is optional in format 2: with N
      *> = 3 the statement GO P-A P-B P-C DEPENDING ON N goes to P-C
      *> (L3). SR2 and SR3 - a paragraph referenced by ALTER consists
      *> only of its header and a format 1 GO TO, and a format 1 GO TO
      *> without a procedure-name stands alone in a single statement
      *> paragraph (P-SW, altered before it runs; §1985:VI.6.7.4 GR1):
      *> GO TO P-SW reaches P-D through the altered statement (L4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P-MAIN.
           GO TO P-A P-B P-C DEPENDING ON N.
           DISPLAY "X1 NOT REACHED".
           GO TO P-END.
       P-A.
           DISPLAY "X2 NOT REACHED".
           GO TO P-END.
       P-B.
           DISPLAY "L1 P-B".
           MOVE 7 TO N.
           GO TO P-A P-B P-C DEPENDING ON N.
           DISPLAY "L2 OUT OF RANGE".
           MOVE 3 TO N.
           GO P-A P-B P-C DEPENDING ON N.
           DISPLAY "X3 NOT REACHED".
           GO TO P-END.
       P-C.
           DISPLAY "L3 P-C".
           ALTER P-SW TO PROCEED TO P-D.
           GO TO P-SW.
       P-SW.
           GO TO.
       P-D.
           DISPLAY "L4 ALTERED".
       P-END.
           STOP RUN.
