      *>--- conformance-case
      *> id: strong02-initialize-alphanumeric-by-noninteger-item
      *> rules: [2002-SR-14.8.19.2-3, 2014-SR-14.9.19.2-3,
      *>    SR-14.9.20.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong02_initialize_replacing_by_valid_senders
      *> source-format: fixed
      *>---
      *> §2002:14.8.19.2 SR3 (§2014:14.9.19.2 SR3, §2023:14.9.20.3
      *> SR4): "For each of the other categories specified in the
      *> REPLACING phrase, a MOVE statement with identifier-2 or
      *> literal-1 as the sending item and an item of the specified
      *> category as the receiving operand shall be valid." S is a
      *> numeric item that is no integer, and MOVE does not allow it for
      *> an alphanumeric item.
      *> Fails if the marked line is accepted in silence.
       PROGRAM-ID. S02INP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4).
       01 S PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INITIALIZE A REPLACING ALPHANUMERIC DATA BY S
           DISPLAY A
           STOP RUN.
