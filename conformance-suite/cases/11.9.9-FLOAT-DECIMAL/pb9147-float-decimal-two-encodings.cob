*>--- conformance-case
*> id: pb9147-float-decimal-two-encodings
*> rules: [FMT-11.9.9.2, 2014-FMT-11.9.8.1]
*> requires: [A.3-13]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 2023 11.9.9.2 (2014 11.9.8.1) encloses encoding-phrase and endianness-phrase in choice
      *> indicators inside braces; 2023 5.2.6.4 (2014 5.2.5.3): "any single alternative shall be
      *> specified only once". Two encoding-phrases are written (kb/Work PB9147).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9147A.
       OPTIONS.
           FLOAT-DECIMAL DEFAULT IS BINARY-ENCODING DECIMAL-ENCODING.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
