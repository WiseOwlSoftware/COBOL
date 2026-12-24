      *>--- conformance-case
      *> id: pb8000_validate_range_invalid
      *> rules: [GR-14.7.8-2, 2002-GR-14.6.7-2,
      *>    2014-GR-14.7.7-2, GR-13.18.63.4-18]
      *> accept: {from: 2002}
      *> requires: [A.4.9, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.7.8 GR2 (§2002:14.6.7 GR2, §2014:14.7.7 GR2):
      *> "When the value of literal-1 is greater than the value
      *> of literal-2 in the collating sequence in effect at
      *> runtime, the EC-RANGE-INVALID exception condition is set
      *> to exist, and, upon completion of any exception
      *> processing, execution proceeds as if the range of values
      *> were empty." The range is "B" THRU "a" IN the alphabet
      *> of the locale en-US, where every form of a letter
      *> precedes the next letter, so "B" is greater than "a".
      *> The statement that evaluates the range is a VALIDATE:
      *> the range is a content-validation entry's, whose values
      *> are determined as the THROUGH phrase describes
      *> (§2023:13.18.63.4 GR18). The first VALIDATE has no
      *> checking for the condition; the second has it, and no
      *> exception-name of the VALIDATE facility is enabled, so
      *> the evaluation of the range is the only effect of stage
      *> three.
      *> Why it can fail: the range is written in the data
      *> division, so its checking is that of the statement that
      *> evaluates it, and a stage that is left out because no
      *> EC-VALIDATE condition is checked evaluates nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8000B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET US IS LOCALE XX
           LOCALE XX IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X.
           88  VALUE "B" THRU "a" IN US VALID.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INVALID.
       H-P.
           DISPLAY "HANDLED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "C" TO V
           DISPLAY "NOT CHECKED"
           VALIDATE V
       >>TURN EC-RANGE-INVALID CHECKING ON
           DISPLAY "CHECKED"
           VALIDATE V
           DISPLAY "END"
           STOP RUN.
