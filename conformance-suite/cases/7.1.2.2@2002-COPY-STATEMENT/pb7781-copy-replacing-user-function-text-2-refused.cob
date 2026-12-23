      *>--- conformance-case
      *> id: pb7781-copy-replacing-user-function-text-2-refused
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> files: [PB7781B.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9, the same words) -
      *> "Function identifiers in text-1 or text-2 shall be
      *> intrinsic function references only"
      *> Text-1 is an intrinsic function reference; text-2 is FUNCTION
      *> MYUF (G), and MYUF is in neither list of intrinsic function
      *> names (§2002:8.11, §2014:8.11).
      *> The words of the operand show it, with no declaration known, so
      *> the COPY statement is refused (kb/Work PB7781). ==pseudo-text==
      *> has no such rule: see pb7781_copy_replacing_identifier_formats.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7781B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY PB7781B REPLACING
             FUNCTION LENGTH (G)
             BY FUNCTION MYUF (G).
           STOP RUN.
