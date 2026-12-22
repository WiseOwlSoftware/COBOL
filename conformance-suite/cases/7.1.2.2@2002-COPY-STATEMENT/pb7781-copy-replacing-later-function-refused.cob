      *>--- conformance-case
      *> id: pb7781-copy-replacing-later-function-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> files: [PB7781D.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9, the same words) -
      *> "Function identifiers in text-1 or text-2 shall be
      *> intrinsic function references only"
      *> CONCAT is an intrinsic function of COBOL-2023 and in neither
      *> list of names before it (§2002:8.11, §2014:8.11).
      *> The words of the operand show it, with no declaration known, so
      *> the COPY statement is refused (kb/Work PB7781). ==pseudo-text==
      *> has no such rule: see pb7781_copy_replacing_identifier_formats.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB7781D REPLACING
             FUNCTION CONCAT (G G)
             BY G.
           STOP RUN.
