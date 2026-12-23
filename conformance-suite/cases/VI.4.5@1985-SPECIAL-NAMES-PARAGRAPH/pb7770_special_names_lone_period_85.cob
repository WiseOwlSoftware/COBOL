      *>--- conformance-case
      *> id: pb7770_special_names_lone_period_85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - the SPECIAL-NAMES paragraph written as its
      *> header and a second period with no clause. §1985:VI.4.5.2
      *> (page VI-13 rendered) prints one bracket holding the
      *> implementor-name, ALPHABET, SYMBOLIC CHARACTERS, CLASS,
      *> CURRENCY and DECIMAL-POINT clauses, EACH in a bracket of its
      *> own, and the period, so all of them may be omitted and the
      *> period written (§1985:IV.2.1.4). SOURCE-COMPUTER and
      *> OBJECT-COMPUTER differ: their computer-name has no bracket
      *> (§1985:VI.4.3.2, §1985:VI.4.4.2), so there the period comes
      *> only with the name (pb5170-lone-second-period-at-85).
      *> Expected: the program compiles and displays its one line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770S5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES. .
       PROCEDURE DIVISION.
       P.
           DISPLAY "OK".
           STOP RUN.
