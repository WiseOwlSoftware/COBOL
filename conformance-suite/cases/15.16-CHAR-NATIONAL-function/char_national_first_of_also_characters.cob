      *>--- conformance-case
      *> id: char_national_first_of_also_characters
      *> rules: [RV-15.16.4-2, 2002-RV-15.14.3-2, 2014-RV-15.15.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.15.3 RV2: "If more than one character has the same
      *> position in the national program collating sequence, the
      *> character returned is the first character defined for that
      *> character position."
      *>
      *> The alphabet gives position 1 to R, Q and S, in that order,
      *> and position 2 to B and A. The first one defined is R for
      *> position 1 and B for position 2, each neither the lowest nor
      *> the highest of its characters in a usual coded character set
      *> where position 1 is concerned. R, Q and S compare equal under
      *> this sequence, so a class condition, which asks which
      *> characters the item holds and not where they collate
      *> (§2014:8.8.4.1.3.3 GR3f), tells them apart.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E17.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-A.
       SPECIAL-NAMES.
           ALPHABET NAT-A FOR NATIONAL IS
               N"R" ALSO N"Q" ALSO N"S"
               N"B" ALSO N"A"
           CLASS ONLY-R FOR NATIONAL IS N"R"
           CLASS ONLY-B FOR NATIONAL IS N"B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC N.
       01  C2 PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION CHAR-NATIONAL (1) TO C1.
           IF C1 IS ONLY-R
               DISPLAY "POSITION 1 IS R"
           ELSE
               DISPLAY "POSITION 1 IS NOT R".
           MOVE FUNCTION CHAR-NATIONAL (2) TO C2.
           IF C2 IS ONLY-B
               DISPLAY "POSITION 2 IS B"
           ELSE
               DISPLAY "POSITION 2 IS NOT B".
           STOP RUN.
