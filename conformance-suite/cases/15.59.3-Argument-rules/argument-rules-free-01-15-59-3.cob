*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-refused-max-argument
*> rules: [AR-15.59.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 15.59.3 rule 1 (FUNCTION MAX): "Argument-1 shall not be of class boolean, message-tag, object, or
      *> pointer, nor shall it be a strongly-typed group item." (cite.py --check 15.59.3 OK, rule 1.)
      *> Both arguments are message tags.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDMAXARGUMENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION MAX(T T)
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDMAXARGUMENT.
*>--- test
*> id: pb31-max-mixed-argument-classes
*> rules: [AR-15.59.3-2]
*> portable: unverified
*>---
      *> ISO 15.59.3 r2 (and 15.63.3 r2 for MIN): "All arguments shall be of the
      *> same class with the exception that mixing of arguments of alphabetic and
      *> alphanumeric classes is allowed." A numeric argument-1 and an
      *> alphanumeric argument-2 are two classes, so the LIST is illegal even
      *> though r1 admits each argument on its own.
      *>
      *> IT WAS ACCEPTED (fix-queue PB31). The screen checked every argument
      *> INDEPENDENTLY and had no cross-argument shape at all, so each position
      *> passed and the illegal list sailed through. The candidate-class set
      *> model makes the rule an INTERSECTION: {numeric} and {alphanumeric} share
      *> nothing, so the list is rejected — while MAX(ZERO "A") stays legal,
      *> because 8.3.3.6.4 GR4 lets ZERO be either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB31NEGMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(9)V99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION MAX(1 "A")
           STOP RUN.
*>--- test
*> id: pb35-zero-length-literal-max-argument
*> rules: [AR-15.59.3-3]
*> portable: unverified
*>---
      *> ISO 15.59.3 rule 3 (MAX): "Argument-1 shall not be a zero-length
      *> literal." 15.63.3 r3 (MIN), 15.71.3 r2 (ORD-MAX) and 15.72.3 r2
      *> (ORD-MIN) state the identical rule; 15.66.3 r3 (NATIONAL-OF) and
      *> 15.85.3 r4 (STANDARD-COMPARE) make six clauses in all, and exactly ONE
      *> of them was enforced before fix-queue PB35 - NATIONAL-OF's, hand-written
      *> in the repertoire checker, so nothing about it generalized.
      *>
      *> The general format is `FUNCTION MAX ( { argument-1 } ... )`, so
      *> "argument-1" IS the whole variadic list and the prohibition covers every
      *> argument, not just the first.
      *>
      *> The rule now rides the argument SCHEMA beside each position's class
      *> rule, and cites its OWN ordinal: MAX's class rule is r1, this is r3.
      *> pb35_zero_length_literal_legal_forms is the companion that pins what
      *> must keep compiling.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB35NEGMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION MAX("" "AB") TO R.
           DISPLAY "R=[" R "]".
           STOP RUN.
