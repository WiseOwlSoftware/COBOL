      *>--- conformance-case
      *> id: renames-thru-bit-area-not-byte-aligned
      *> rules: [SR-13.18.45.3-10, 2014-SR-13.18.45.2-10]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.45.3 SR10: "The area described by data-name-2
      *> THROUGH data-name-3 shall define an integral number of bytes."
      *> Same-level bit items share bytes (§2023:8.5.1.6.3): A and B
      *> fill the first byte, C the second, D and E the third. B THRU D
      *> is 16 bits, but it begins at the fifth bit of the first byte
      *> and ends inside the third, so it covers no byte whole at either
      *> end and defines no integral number of bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNBITUA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 1(4) USAGE BIT VALUE B"1000".
          05 B PIC 1(4) USAGE BIT VALUE B"0100".
          05 C PIC 1(8) USAGE BIT VALUE B"00101101".
          05 D PIC 1(4) USAGE BIT VALUE B"0001".
          05 E PIC 1(4) USAGE BIT VALUE B"1111".
       66 RU RENAMES B THRU D.
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
