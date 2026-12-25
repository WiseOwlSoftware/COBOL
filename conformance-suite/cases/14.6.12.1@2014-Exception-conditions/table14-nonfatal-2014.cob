      *>--- conformance-case
      *> id: table14-nonfatal-2014
      *> rules: [2014-GR-14.6.12.1.5-T14.8, 2014-GR-14.6.12.1.5-T14.11]
      *> accept: [2014]
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> Table 14 of §2014:14.6.12.1.5, names the 2014 text adds: they
      *> stand there with the category NF. After the USE procedure of
      *> its level-2 name has completed normally, execution continues
      *> with the next statement (§2014:14.6.12.1.3 rule 2).
      *> Fails if a name is unknown, stands under another level-2 name
      *> (another word is printed) or is fatal: the run unit then ends
      *> after the declarative (§2014:14.6.12.1.2 rule 2), and AFTER and
      *> every later line are missing.
       >>TURN EC-BOUND-OVERFLOW CHECKING ON
       >>TURN EC-BOUND-SET CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T14NN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND.
       D1-P.
           DISPLAY "BOUND "
               FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           RAISE EXCEPTION EC-BOUND-OVERFLOW.
           DISPLAY "AFTER".
           RAISE EXCEPTION EC-BOUND-SET.
           DISPLAY "AFTER".
           STOP RUN.
