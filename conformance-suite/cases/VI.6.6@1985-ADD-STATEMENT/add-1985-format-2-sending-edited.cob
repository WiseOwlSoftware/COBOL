      *>--- conformance-case
      *> id: add-1985-format-2-sending-edited
      *> rules: [1985-SR-VI.6.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: add-1985-format-2-sending-edited-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.6.6.3 SR1: in formats 1 and 2 each identifier shall
      *> refer to an elementary numeric item, one following GIVING to an
      *> elementary numeric or numeric edited item; in format 3 each
      *> identifier shall refer to a group item. Here an identifier
      *> before GIVING is numeric edited. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADD854.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 1.
       01 M PIC 9(3) VALUE 2.
       01 R PIC 9(4) VALUE 0.
       01 E PIC ZZ9.
       01 X PIC X(4) VALUE "0000".
       01 G.
          05 A PIC 9(3) VALUE 1.
       01 H.
          05 A PIC 9(3) VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD E N GIVING R
           DISPLAY "DONE"
           STOP RUN.
