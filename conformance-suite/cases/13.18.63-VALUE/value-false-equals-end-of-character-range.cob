*>--- conformance-case
*> id: value-false-equals-end-of-character-range
*> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
*>    2002-SR-13.16.61.2-19]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb555-false-in-collated-range-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR27 b): "when literal-2 is of class
      *> alphanumeric or national, and the runtime collating sequence
      *> is known, the value of literal-4 shall not be equal to the
      *> value of any literal-2 or any value in the range of any
      *> occurrence of literal-2 through literal-3, inclusive."
      *> (§2002:13.16.61.2 SR19 and §2014:13.18.63.2 SR22 say the
      *> same.)
      *> Literal-4 is "X", the upper end of the range "Z" THRU "X" in
      *> the alphabet MYALPH. A compiler that leaves the upper end out
      *> of a range of characters accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. VFALSEND.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET MYALPH IS "Z" "Y" "X" "A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC X VALUE "Y".
   88 CN VALUE "Z" THRU "X" IN MYALPH WHEN SET TO FALSE IS "X". *> <<
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
