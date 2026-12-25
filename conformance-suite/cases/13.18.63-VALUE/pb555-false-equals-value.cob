*>--- conformance-case
*> id: pb555-false-equals-value
*> rules: [SR-13.18.63.3-27, 2014-SR-13.18.63.2-22,
*>    2002-SR-13.16.61.2-19]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb555-false-equals-value-ok
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR27: "The value of literal-4 shall not be equal
      *> to the value of any occurrence of literal-2. When the THROUGH
      *> phrase is specified ... the value of literal-4 shall not be equal
      *> to ... any value in the range of any occurrence of literal-2
      *> through literal-3, inclusive." (§2002:13.16.61.2 SR19 and
      *> §2014:13.18.63.2 SR22 say the same.)
      *> This leg: literal-4 (the FALSE literal) equals literal-2.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB555A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC 9 VALUE 1.
   88 CN VALUE 1 WHEN SET TO FALSE IS 1. *> <<
PROCEDURE DIVISION.
    IF CN DISPLAY "Y" ELSE DISPLAY "N" END-IF.
    STOP RUN.
