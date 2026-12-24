*>--- conformance-case
*> id: pb555-false-in-collated-range
*> rules: [SR-13.18.63.3-27, SR-13.18.63.3-32,
*>    2014-SR-13.18.63.2-22, 2002-SR-13.16.61.2-19]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb555-false-in-collated-range-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR27: "The value of literal-4 shall not be equal
      *> to the value of any occurrence of literal-2. When the THROUGH
      *> phrase is specified ... the value of literal-4 shall not be equal
      *> to ... any value in the range of any occurrence of literal-2
      *> through literal-3, inclusive." (§2002:13.16.61.2 SR19 and
      *> §2014:13.18.63.2 SR22 say the same.)
      *> This leg (b): literal-4 lies in an alphanumeric range whose
      *> sequence the program names (the alphabet MYALPH).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB555B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET MYALPH IS "Z" "Y" "X" "A".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC X VALUE "Y".
   88 CN VALUE "Z" THRU "X" IN MYALPH WHEN SET TO FALSE IS "Y". *> <<
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
