      *>--- conformance-case
      *> id: g2002-hex-alnum-literal-zero-length
      *> rules: [2002-SR-8.3.1.2.1.2-1, 2002-FMT-8.3.1.2.1.1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-hex-alnum-literal-160-positions
      *>---
      *> §2002:8.3.1.2.1.2 SR1, under ALL FORMATS: "The length of an
      *> alphanumeric literal, excluding the separators that delimit the
      *> literal, shall be greater than zero and less than or equal to
      *> 160 alphanumeric character positions." Two hexadecimal digits
      *> are one position (SR6 leaves the number to the implementor).
      *> The marked statement has X"", a hexadecimal literal of no
      *> character. Literals of zero length are new in 2014.
      *> Fails if the lower limit is kept for format 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALN04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE X""
           TO W
           IF W (160:1) = X"41" AND W (161:1) = SPACE
               DISPLAY "160 POSITIONS"
           END-IF
           STOP RUN.
