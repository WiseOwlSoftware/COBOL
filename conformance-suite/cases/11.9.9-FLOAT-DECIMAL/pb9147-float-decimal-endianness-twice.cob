*>--- conformance-case
*> id: pb9147-float-decimal-endianness-twice
*> rules: [FMT-11.9.9.2, 2014-FMT-11.9.8.1]
*> requires: [A.3-13]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 2023 11.9.9.2 (2014 11.9.8.1) encloses encoding-phrase and endianness-phrase in choice
      *> indicators inside braces; 2023 5.2.6.4 (2014 5.2.5.3): "any single alternative shall be
      *> specified only once". The endianness-phrase is written before and after the
      *> encoding-phrase (kb/Work PB9147).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9147B.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS HIGH-ORDER-LEFT
               DECIMAL-ENCODING HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
