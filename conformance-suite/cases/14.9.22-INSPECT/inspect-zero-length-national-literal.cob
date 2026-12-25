      *>--- conformance-case
      *> id: inspect-zero-length-national-literal
      *> rules: [SR-14.9.22.3-3, 2014-SR-14.9.21.2-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: inspect-zero-length-national-literal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.3 SR3 (§2014:14.9.21.2 SR3): "Each literal shall
      *> be an alphanumeric, boolean, or national literal", and
      *> literal-1 "shall not be a zero-length literal". Literal-1 of
      *> the marked statement is a zero-length national literal, of
      *> the class of X. Fails if only "" is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPZLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(5) VALUE N"AAXAA".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT X TALLYING N FOR ALL N""
           IF N = 1
               DISPLAY "N=1"
           END-IF
           STOP RUN.
