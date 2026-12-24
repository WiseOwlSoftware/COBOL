      *>--- conformance-case
      *> id: l1c33_turn_within_statement
      *> rules: [GR-7.3.25.4-5, 2014-GR-7.3.20.3-4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> TURN inside a statement, in an ADD whose own ON SIZE ERROR
      *> phrase is specified. §2002:7.2.19.3 GR4: "If specified within
      *> a statement, the TURN directive does not apply to that
      *> statement." It applies to the procedure division statements
      *> that follow, so the nested ADD 1 TO B is under EC-SIZE
      *> checking.
      *> §2002:14.6.4: checking of a size error condition is enabled by
      *> "specifying the SIZE ERROR phrase of an arithmetic statement,
      *> or by using a TURN directive"; "When the SIZE ERROR phrase is
      *> specified for an arithmetic statement, checking for the size
      *> error condition is enabled for the arithmetic operations" of
      *> it. A result too large for its receiver sets
      *> EC-SIZE-TRUNCATION (§2002:14.6.4), and with checking enabled
      *> "the associated exception condition is raised, the last
      *> exception status is set to indicate that exception condition"
      *> (§2002:14.5.12.1); EXCEPTION-STATUS returns that name, 31
      *> characters wide (§2002:15.28.2 RV1).
      *> DERIVATION. A and B are PIC 9 VALUE 9, so every ADD 1 is a
      *> size error.
      *>   The outer ADD 1 TO A: the TURN within it does not apply to
      *>   it, but its own ON SIZE ERROR phrase enables checking, so
      *>   EC-SIZE-TRUNCATION is raised and its phrase shows it
      *>   -> "P1 [EC-SIZE-TRUNCATION<13 spaces>]".
      *>   The nested ADD 1 TO B follows the TURN in source order and
      *>   has its own phrase: EC-SIZE-TRUNCATION again
      *>   -> "P2 [EC-SIZE-TRUNCATION<13 spaces>]".
      *>   A and B are unchanged (size error with the phrase specified)
      *>   -> "A=9 B=9".
      *> An implementation that raised no exception for the outer ADD
      *> (reading the TURN rule alone) would show spaces on P1.
      *> EDITION: >>TURN and FUNCTION EXCEPTION-STATUS are COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 9 VALUE 9.
       01  A-E PIC X.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       M1.
           ADD 1 TO A
       >>TURN EC-SIZE CHECKING ON
             ON SIZE ERROR
               DISPLAY "P1 [" FUNCTION EXCEPTION-STATUS "]"
               ADD 1 TO B
                 ON SIZE ERROR
                   DISPLAY "P2 [" FUNCTION EXCEPTION-STATUS "]"
               END-ADD
           END-ADD.
           MOVE A TO A-E
           MOVE B TO B-E
           DISPLAY "A=" A-E " B=" B-E.
           STOP RUN.
