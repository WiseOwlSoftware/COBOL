      *>--- conformance-case
      *> id: quotation_symbols_and_class_of_national_literals
      *> rules: [2002-SR-8.3.1.2.4.2-3, 2002-GR-8.3.1.2.4.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.2 SR3: two quotation symbols of the
      *> literal's own kind are one in its content. N"A""B" and
      *> N'A''B' have three characters, the middle one the
      *> quotation mark and the apostrophe; the other kind of
      *> symbol is itself, so N"A'B" is the same as N'A''B' and
      *> N"A''B" has four.
      *> §2002:8.3.1.2.4.3 GR2: the literal is of class and
      *> category national: it has as many bytes as a national item
      *> of its length (§2002:15.12.3).
      *> Fails if the pair is kept as two characters, if a pair of
      *> the other kind is made one, or if the literal has the
      *> bytes of an alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATQUO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC 9.
       01  L-X PIC X.
       01  W PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (N"A""B") TO L
           PERFORM SHOW-L
           MOVE FUNCTION LENGTH (N'A''B') TO L
           PERFORM SHOW-L
           MOVE FUNCTION LENGTH (N"A''B") TO L
           PERFORM SHOW-L
           MOVE N"A""B" TO W
           IF W(2:1) = QUOTE
               DISPLAY "QUOTATION MARK"
           ELSE
               DISPLAY "WRONG: QUOTATION MARK"
           END-IF
           IF FUNCTION BYTE-LENGTH (N"A""B") = FUNCTION BYTE-LENGTH (W)
               DISPLAY "NATIONAL BYTES"
           ELSE
               DISPLAY "WRONG: NATIONAL BYTES"
           END-IF
           MOVE N'A''B' TO W
           IF W = N"A'B"
               DISPLAY "SAME LITERAL"
           ELSE
               DISPLAY "WRONG: SAME LITERAL"
           END-IF
           STOP RUN.
       SHOW-L.
           MOVE L TO L-X
           DISPLAY "LENGTH " L-X.
