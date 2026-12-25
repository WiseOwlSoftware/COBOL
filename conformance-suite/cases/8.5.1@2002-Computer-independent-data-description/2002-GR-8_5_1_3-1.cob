      *>--- conformance-case
      *> id: 2002-GR-8_5_1_3-1
      *> rules: [2002-GR-8.5.1.3-1, 2014-GR-8.5.1.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.3 GR1, §2014:8.5.1.3 GR1: a combining character is
      *> a character position of its own. The symbolic characters are
      *> the ordinal numbers 102 and 770 of the alphabet UTF-16: X"0065",
      *> the letter e, and X"0301", the acute accent that combines with
      *> it. STRING moves its pointer by two, INSPECT counts two, and
      *> reference modification selects the accent. A compiler that
      *> counts what the reader sees, one accented letter, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMBTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET W16 FOR NATIONAL IS UTF-16
           SYMBOLIC CHARACTERS FOR NATIONAL EE IS 102 IN W16
           SYMBOLIC CHARACTERS FOR NATIONAL AC IS 770 IN W16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC N(2).
       01  P PIC 9 VALUE 1.
       01  T PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING EE AC DELIMITED BY SIZE INTO X WITH POINTER P
           IF P = 3 DISPLAY "STRING 2" ELSE DISPLAY "STRING NOT 2".
           INSPECT X TALLYING T FOR CHARACTERS
           IF T = 2 DISPLAY "TALLY 2" ELSE DISPLAY "TALLY NOT 2".
           IF X (1:1) = EE AND X (2:1) = AC DISPLAY "REFMOD OK"
           ELSE DISPLAY "REFMOD BAD".
           STOP RUN.
