      *>--- conformance-case
      *> id: suite14_hexadecimal_literal_in_expressions
      *> rules: [SR-8.3.3.2.3-6, 2002-SR-8.3.1.2.1.2-6,
      *>    2014-SR-8.3.1.2.1.2-6, 2002-GR-8.3.1.2.1.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> A hexadecimal alphanumeric literal as a function argument, as an
      *> operand of a concatenation and as the last part of an ALL
      *> literal (§2014:8.3.1.2.1.2 SR6, §2023:8.3.3.2.3 SR6). Two digits
      *> are one character. Which character they stand for is the
      *> implementor's, so the second position is compared with the
      *> literal itself. ALL "A" & X"42" repeats two characters to the
      *> length of the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14HXEX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(4).
       01 W PIC X(4).
       01 V PIC X(4) VALUE ALL "A" & X"42".
       01  L-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE LENGTH(X"4142") TO L.
           MOVE L TO L-E
           DISPLAY "X=" L-E.
           MOVE "Z" & X"41" TO W.
           IF W (1:1) = "Z" AND W (2:1) = X"41"
                   AND W (3:2) = SPACES
               DISPLAY "CONCATENATION"
           END-IF.
           IF V (1:1) = "A" AND V (2:1) = X"42"
                   AND V (3:2) = V (1:2)
               DISPLAY "ALL REPEATED"
           END-IF.
           STOP RUN.
