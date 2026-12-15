      *>--- conformance-case
      *> id: pb297_figurative_pair_relation
      *> rules: [GR-8.4.3.3.4-4, GR-8.8.4.2.7-1, GR-8.8.4.2.7-2, 1985-GR-VI.6.3.1.1.2-L2.1,
      *>    1985-GR-VI.6.3.1.1.2-L2.2]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB297G2.
      *> WiseOwl's own test: a relation of two figurative constants, which
      *> references no variable, so it is no program of §1985:VI.6.3.1.1
      *> ("The relation condition must contain at least one reference to a
      *> variable"); WiseOwl compiles it with a warning and evaluates it as
      *> written (docs/conformance/3/D-RELLITERAL.md), by the sizes the
      *> figurative constants are given.  No data item is associated with
      *> either operand, so ISO 8.3.3.6.4 GR2 does not apply and GR3 gives
      *> each figurative its own length.
      *>  T01 ALL "ab" and ALL "aba": GR3 c) gives each "the length of
      *>      literal-1" -> "ab" and "aba"; 8.8.4.2.7 rule 2 extends the
      *>      shorter with a space -> "ab " vs "aba", differing at
      *>      position 3 -> N.
      *>  T02 GR3 b) - "When a figurative constant is other than ALL
      *>      literal-1, the length of the string is one character" ->
      *>      one LOW-VALUE against one LOW-VALUE -> Y.
      *>  T03 GR3 b) gives SPACE one position, GR3 c) gives ALL "  "
      *>      two; rule 2 space-extends the shorter -> Y.
       PROCEDURE DIVISION.
       MAIN.
           IF ALL "ab" = ALL "aba"
              DISPLAY "T01=Y" ELSE DISPLAY "T01=N" END-IF
           IF LOW-VALUE = LOW-VALUE
              DISPLAY "T02=Y" ELSE DISPLAY "T02=N" END-IF
           IF SPACE = ALL "  "
              DISPLAY "T03=Y" ELSE DISPLAY "T03=N" END-IF
           STOP RUN.
