      *>--- conformance-case
      *> id: initialize-replacing-category-of-no-item
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    initialize-replacing-category-of-no-item-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR4 (§2014:14.9.19.2 SR3, §2002:14.8.19.2
      *> SR3): "For each of the other categories specified in the
      *> REPLACING phrase, a MOVE statement with identifier-2 or
      *> literal-1 as the sending item and an item of the specified
      *> category as the receiving operand shall be valid."
      *> The rule asks this of each category specified in the phrase,
      *> whether identifier-1 has an item of it or not. X is
      *> alphanumeric; the category NUMERIC reaches no item, and its
      *> sending item S is alphabetic, which no MOVE statement sends
      *> to a numeric item. A compiler that checks the items of
      *> identifier-1 accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INRCNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "XYZ".
       01 S PIC A(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
<<         INITIALIZE X REPLACING ALPHANUMERIC BY "P" NUMERIC BY S.
           DISPLAY "[" X "]".
           STOP RUN.
