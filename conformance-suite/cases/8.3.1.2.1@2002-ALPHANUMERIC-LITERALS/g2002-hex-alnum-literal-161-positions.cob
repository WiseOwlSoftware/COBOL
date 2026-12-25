      *>--- conformance-case
      *> id: g2002-hex-alnum-literal-161-positions
      *> rules: [2002-SR-8.3.1.2.1.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-hex-alnum-literal-160-positions
      *>---
      *> §2002:8.3.1.2.1.2 SR1, under ALL FORMATS: "The length of an
      *> alphanumeric literal, excluding the separators that delimit the
      *> literal, shall be greater than zero and less than or equal to
      *> 160 alphanumeric character positions." Two hexadecimal digits
      *> are one position (SR6 leaves the number to the implementor).
      *> The marked statement has a hexadecimal literal of 322 digits,
      *> 161 positions; its control has 160.
      *> Fails if the upper limit is kept for format 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALN06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE X"414141414141414141414141414141414141414141414141414141
      -    "414141414141414141414141414141414141414141414141414141414141
      -    "414141414141414141414141414141414141414141414141414141414141
      -    "414141414141414141414141414141414141414141414141414141414141
      -    "414141414141414141414141414141414141414141414141414141414141
      -    "4141414141414141414141414141"
           TO W
           IF W (160:1) = X"41" AND W (161:1) = SPACE
               DISPLAY "160 POSITIONS"
           END-IF
           STOP RUN.
