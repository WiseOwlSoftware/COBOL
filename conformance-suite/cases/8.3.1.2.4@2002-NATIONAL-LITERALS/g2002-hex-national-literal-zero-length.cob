      *>--- conformance-case
      *> id: g2002-hex-national-literal-zero-length
      *> rules: [2002-FMT-8.3.1.2.4.1, 2002-SR-8.3.1.2.4.2-1]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-hex-national-literal-160-positions
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.2 SR1, under ALL FORMATS: "The length of a
      *> national literal, excluding the separators that delimit the
      *> literal, shall be greater than zero and less than or equal to
      *> 160 national character positions." SR5 leaves to the
      *> implementor how many hexadecimal digits are one position; the
      *> program takes four, the digits of a UTF-16 code unit.
      *> The marked statement has NX"", a hexadecimal literal of no
      *> character. Literals of zero length are new in 2014.
      *> Fails if the lower limit is kept for format 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE NX""
               TO N1
           IF N1 (160:1) = NX"0041" AND N1 (161:1) = SPACE
               DISPLAY "160 POSITIONS"
           END-IF
           STOP RUN.
