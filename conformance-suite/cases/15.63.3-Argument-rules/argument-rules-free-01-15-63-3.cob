*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-refused-min-argument
*> rules: [AR-15.63.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 15.63.3 rule 1 (FUNCTION MIN): "Argument-1 shall not be of class boolean, message-tag, object, or
      *> pointer, nor shall it be a strongly-typed group item." (cite.py --check 15.63.3 OK, rule 1.)
      *> Both arguments are message tags.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDMINARGUMENT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION MIN(T T)
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDMINARGUMENT.
*>--- test
*> id: stat-min-zero-length-literal-argument
*> rules: [AR-15.63.3-3]
*> portable: unverified
*>---
      *> ISO §2023:15.63.3 AR3 (MIN): "Argument-1 shall not be a zero-length literal."
      *>
      *> §2023:15.63.2's general format is `FUNCTION MIN ( { argument-1 } ... )`, so
      *> "argument-1" NAMES THE WHOLE VARIADIC LIST and the prohibition covers every
      *> written position, not merely the first. This fixture puts the zero-length
      *> literal at POSITION 3 OF 3 — the axis pb35-zero-length-literal-max-argument
      *> (position 1, and MAX's §2023:15.59.3 AR3) does not vary.
      *>
      *> WHY THE DIAGNOSTIC IS EVIDENCE FOR RULE 3 AND NOT MERELY FOR A REJECTION.
      *> §2023:15.63.3 has exactly three argument rules and the other two cannot fire on
      *> this list: r1 is a NEGATIVE class list ("shall not be of class boolean,
      *> message-tag, object, or pointer, nor ... a strongly-typed group item") and
      *> class alphanumeric is on none of it; r2 ("All arguments shall be of the same
      *> class ...") is satisfied because all three arguments are alphanumeric
      *> literals (§2023:8.5.2.1 Table 2). Rule 3 is the only rule this program violates.
      *>
      *> THE TEST IS ON THE LITERAL, NEVER ON A WIDTH. The clause says "zero-length
      *> LITERAL" in those words; the legal complement — a zero-length ITEM, a
      *> figurative constant, an item operand of any width — is pinned by
      *> 2023/pb35_zero_length_literal_legal_forms, which must keep compiling.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1MIN03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION MIN("AB" "CD" "") TO R.
           DISPLAY "R=[" R "]".
           STOP RUN.
