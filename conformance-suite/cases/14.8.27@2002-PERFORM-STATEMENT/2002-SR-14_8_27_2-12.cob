      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-12
      *> rules: [2002-SR-14.8.27.2-12, 2014-SR-14.9.27.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR12 (PERFORM statement). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.27.2 SR12: "Procedure-name-2 shall be the name of
      *> either a paragraph or a section in the same source element as
      *> that in which the PERFORM statement is specified." The nested
      *> program's PERFORM THRU names OUTER-P, a paragraph of the
      *> containing program (another source element).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNERP".
           STOP RUN.
       OUTER-P.
           DISPLAY "OUTER".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
       I-MAIN.
           PERFORM I-P1 THRU OUTER-P.
           EXIT PROGRAM.
       I-P1.
           DISPLAY "I-P1".
       I-P2.
           DISPLAY "I-P2".
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
