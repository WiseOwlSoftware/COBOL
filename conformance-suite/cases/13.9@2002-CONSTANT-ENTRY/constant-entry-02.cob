      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-constant-arith-floating-operand
      *> rules: [2002-SR-13.9.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR7 - "Arithmetic-expression-1 shall be formed in
      *> accordance with 7.2.5, Compile-time arithmetic expressions, with
      *> the exception that all of the operands shall be literals and
      *> none shall be compilation-variable-names."
      *> §2002:7.2.5.1 SR1b "All operands shall be fixed-point numeric
      *> literals": 1.5E1 is a floating-point numeric literal.
      *> The constant entry is written under a CD (§2002:A.1.1), the
      *> 2002-only position; the accepted forms are
      *> g2002_constant_entries_under_cd. Refused COBOL1547 at the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01  K CONSTANT AS 1.5E1 + 1.
       PROCEDURE DIVISION.
           MOVE K TO W
           DISPLAY "W=" W
           STOP RUN.
      *>--- test
      *> id: g2002-constant-arith-standard-range
      *> rules: [2002-SR-13.9.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR7 - "Arithmetic-expression-1 shall be formed in
      *> accordance with 7.2.5, Compile-time arithmetic expressions, with
      *> the exception that all of the operands shall be literals and
      *> none shall be compilation-variable-names."
      *> §2002:7.2.5.1 SR1c "the value of the standard intermediate data
      *> item after each operation is within the range specified in
      *> 8.8.1.3.1.1" (magnitude below 10**1000): 35 factors of 31 nines
      *> pass 10**1000 by the 33rd multiplication, before any division.
      *> The constant entry is written under a CD (§2002:A.1.1), the
      *> 2002-only position; the accepted forms are
      *> g2002_constant_entries_under_cd. Refused COBOL1547 at the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS TL
           STATUS KEY IS SK.
       01 K CONSTANT AS 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           * 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999
           / 9999999999999999999999999999999.
       PROCEDURE DIVISION.
           MOVE K TO W
           DISPLAY "W=" W
           STOP RUN.
      *>--- test
      *> id: g2-constant-cd-from-undefined-variable
      *> rules: [2002-SR-13.9.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR8 - "Compilation-variable-name-1 shall be a
      *> compilation-variable-name for which the defined condition is
      *> currently true". CV is defined and then set OFF by the DEFINE
      *> directive (§2002:7.2.9.3 GR2), so its defined condition is
      *> false where KC, a constant entry under a CD (§2002:13.1.1),
      *> names it; the
      *> program is refused at the KC entry (it fails if the OFF
      *> variable's old text is used or the entry compiles).
       >>DEFINE CV AS "ABC"
       >>DEFINE CV OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CNP03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KC CONSTANT FROM CV.
       01  CDREC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-constant-cd-duplicate-mismatch
      *> rules: [2002-SR-13.9.2-9]
      *> portable: unverified
      *>---
      *> §2002:13.9.2 SR9 - "If constant-name-1 duplicates another
      *> constant-name, the specification of arithmetic-expression-1,
      *> literal-1, data-name-1, data-name-2, or
      *> compilation-variable-name-1 shall be the same as specified in
      *> the other constant-name". KD is AS 5 in working-storage and
      *> AS 6 in a constant entry under a CD (§2002:13.1.1): the
      *> specifications differ, so the program is refused at the second
      *> KD entry (it fails if the CD entry is not compared with the
      *> working-storage one and the program compiles).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CON04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KD CONSTANT AS 5.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  KD CONSTANT AS 6.
       01  CDREC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "COMPILED"
           STOP RUN.
