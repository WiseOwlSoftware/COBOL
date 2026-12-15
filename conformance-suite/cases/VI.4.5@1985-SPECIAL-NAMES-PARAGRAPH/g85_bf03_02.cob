      *>--- conformance-case
      *> id: g85_bf03_02
      *> rules: [1985-GR-VI.4.5.4-5, 1985-GR-VI.4.5.4-6]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR6 - "If more than one character has the
      *> lowest position in the program collating sequence, the first
      *> character specified is associated with the figurative
      *> constant LOW-VALUE." The ALSO phrase assigns "the characters
      *> of the native character set specified by the value of
      *> literal-1 and literal-3 ... to the same ordinal position"
      *> (GR4d.6), so ALPHABET AL IS "M" ALSO "N" "B" "A" gives "M"
      *> and "N" the one lowest position. LOW-VALUE is therefore "M",
      *> the first specified, and not "N".
      *> §1985:VI.4.5.4 GR5 - "The character that has the highest
      *> ordinal position in the program collating sequence is
      *> associated with the figurative constant HIGH-VALUE". The
      *> characters the literal phrase does not specify "assume a
      *> position ... greater than any of the explicitly specified
      *> characters" (GR4d.3), so HIGH-VALUE is none of "M", "N", "B"
      *> and "A": it compares greater than each of them. The
      *> comparisons read only the places the literals fix. Which
      *> unspecified character HIGH-VALUE is, is the native collating
      *> sequence's and the implementor's, so the program displays
      *> only the comparisons.
      *> Each leg fails if LOW-VALUE is "N", or if HIGH-VALUE
      *> precedes a character of the sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0302.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "M" ALSO "N" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE LOW-VALUE TO L.
           DISPLAY "LOW=" L.
           IF HIGH-VALUE > "M" DISPLAY "HIGH>M".
           IF HIGH-VALUE > "N" DISPLAY "HIGH>N".
           IF HIGH-VALUE > "B" DISPLAY "HIGH>B".
           IF HIGH-VALUE > "A" DISPLAY "HIGH>A".
           STOP RUN.
