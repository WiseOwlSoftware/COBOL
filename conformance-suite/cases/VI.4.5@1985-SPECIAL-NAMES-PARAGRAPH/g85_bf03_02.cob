      *>--- conformance-case
      *> id: g85_bf03_02
      *> rules: [1985-GR-VI.4.5.4-5, 1985-GR-VI.4.5.4-6,
      *>    2002-GR-12.2.6.3-9, 1985-GR-VI.4.5.4-4]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR6 - "If more than one character has the
      *> lowest position in the program collating sequence, the first
      *> character specified is associated with the figurative
      *> constant LOW-VALUE." The ALSO phrase assigns "the characters
      *> of the native character set specified by the value of
      *> literal-1 and literal-3 ... to the same ordinal position"
      *> (GR4d.6), so ALPHABET AL IS "N" ALSO "M" ALSO "P" "B" "A"
      *> gives "N", "M" and "P" the one lowest position. LOW-VALUE is
      *> therefore "N", the first specified, and neither "P", the last
      *> specified, nor "M", which comes before "N" in ASCII and EBCDIC.
      *> §2002:12.2.6.3 GR9 is the same rule.
      *> §1985:VI.4.5.4 GR5 - "The character that has the highest
      *> ordinal position in the program collating sequence is
      *> associated with the figurative constant HIGH-VALUE". The
      *> characters the literal phrase does not specify "assume a
      *> position ... greater than any of the explicitly specified
      *> characters" (GR4d.3), so HIGH-VALUE is none of "N", "M", "P",
      *> "B" and "A": it compares greater than each of them. The
      *> comparisons read only the places the literals fix. Which
      *> unspecified character HIGH-VALUE is, is the native collating
      *> sequence's and the implementor's, so the program displays
      *> only the comparisons, each against a data item that holds the
      *> literal: a relation condition "must contain at least one
      *> reference to a variable" (§1985:VI.6.3.1.1).
      *> Each leg fails if LOW-VALUE is "M" or "P", or if HIGH-VALUE
      *> precedes a character of the sequence.
      *> The last three lines compare the two ALSO characters with
      *> literal-1: "M" and "P" are equal to "N", and "P", like "N", is
      *> before "B". "P=N" and "P<B" fail if only the first ALSO
      *> phrase of a literal has an effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0302.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "N" ALSO "M" ALSO "P" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC X.
       01  CM PIC X VALUE "M".
       01  CN PIC X VALUE "N".
       01  CP PIC X VALUE "P".
       01  CB PIC X VALUE "B".
       01  CA PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           MOVE LOW-VALUE TO L.
           DISPLAY "LOW=" L.
           IF HIGH-VALUE > CM DISPLAY "HIGH>M".
           IF HIGH-VALUE > CN DISPLAY "HIGH>N".
           IF HIGH-VALUE > CP DISPLAY "HIGH>P".
           IF HIGH-VALUE > CB DISPLAY "HIGH>B".
           IF HIGH-VALUE > CA DISPLAY "HIGH>A".
           IF CM = CN DISPLAY "M=N".
           IF CP = CN DISPLAY "P=N".
           IF CP < CB DISPLAY "P<B".
           STOP RUN.
