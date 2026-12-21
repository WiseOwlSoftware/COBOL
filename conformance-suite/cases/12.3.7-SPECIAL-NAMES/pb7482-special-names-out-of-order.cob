      *>--- conformance-case
      *> id: pb7482-special-names-out-of-order
      *> rules: [FMT-12.3.7.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7482. §2023:5.2.1 (§2014:5.2, §2002:5.1 the same;
      *> §1985:IV.2.1 at 85): the clauses of a general format "shall be
      *> written in the compilation group in the sequence given in the
      *> general format, unless otherwise specified by the rules of
      *> that format" (cite.py: OK), and no syntax rule of the
      *> SPECIAL-NAMES paragraph frees its order. Every edition's figure
      *> (§2023:12.3.7.2, §2014:12.3.6.1, §2002:12.2.6.1,
      *> §1985:VI.4.5.2) prints the ALPHABET clause before CLASS and
      *> both before DECIMAL-POINT. This paragraph writes them in the
      *> reverse order, so it is refused at every edition: COBOL2987 at
      *> the CLASS clause (after DECIMAL-POINT) and at the ALPHABET
      *> clause (after both).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7482C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA
           CLASS PB7482-HEXA IS "0" THRU "9" "A" THRU "F"
           ALPHABET PB7482-ASC IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-HEX     PIC X(4) VALUE "1F0A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-HEX IS PB7482-HEXA DISPLAY "HEX" END-IF
           STOP RUN.
