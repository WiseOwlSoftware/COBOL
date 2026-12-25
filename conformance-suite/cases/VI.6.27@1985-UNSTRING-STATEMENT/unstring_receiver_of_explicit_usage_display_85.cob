      *>--- conformance-case
      *> id: unstring_receiver_of_explicit_usage_display_85
      *> rules: [1985-SR-VI.6.27.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.3 SR3: identifier-4 may be alphabetic,
      *> alphanumeric or numeric "and must be described implicitly or
      *> explicitly, as USAGE IS DISPLAY". Each receiver has the
      *> USAGE clause, on the item or on its group (N1). The fields
      *> of AB,X9,12 go to them. Fails if a compiler takes only
      *> receivers without the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSEXPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(8) VALUE "AB,X9,12".
       01  A1 PIC AA USAGE IS DISPLAY.
       01  X1 PIC XX USAGE DISPLAY.
       01  G1 USAGE IS DISPLAY.
           05  N1 PIC 99.
       01  N1-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           UNSTRING SRC DELIMITED BY "," INTO A1 X1 N1.
           MOVE N1 TO N1-E.
           DISPLAY A1 " " X1 " " N1-E.
           STOP RUN.
