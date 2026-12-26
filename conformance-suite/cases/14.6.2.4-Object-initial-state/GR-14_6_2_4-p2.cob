      *>--- conformance-case
      *> id: GR-14_6_2_4-p2
      *> rules: [GR-14.6.2.4-p2, 2014-GR-14.6.2.2-p2, GR-14.6.2.4-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.4: "Before object data is placed in the initial
      *> state, the initial alphanumeric and national program collating
      *> sequences are determined as specified in 12.3.6,
      *> OBJECT-COMPUTER paragraph." LOW-VALUE is the character with
      *> the lowest ordinal position in the program collating sequence,
      *> so its value in a VALUE clause depends on that sequence. REV
      *> and NREV put Z at the lowest position. The comparisons are for
      *> equality, which no collating sequence changes.
      *> Fails if the object data is initialized with the native
      *> sequences: the NOT Z lines print, for an instance object or for
      *> the factory object.
       IDENTIFICATION DIVISION.
       CLASS-ID. CCOL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS REV FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "Y" "X"
           ALPHABET NREV FOR NATIONAL IS N"Z" N"Y" N"X".
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FL PIC X(3) VALUE LOW-VALUE.
       01 FNL PIC N(3) VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWF.
       PROCEDURE DIVISION.
       S.
           IF FL = "ZZZ" DISPLAY "FACTORY Z"
           ELSE DISPLAY "FACTORY NOT Z" END-IF.
           IF FNL = N"ZZZ" DISPLAY "FACTORY NATIONAL Z"
           ELSE DISPLAY "FACTORY NATIONAL NOT Z" END-IF.
       END METHOD SHOWF.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC X(3) VALUE LOW-VALUE.
       01 NL PIC N(3) VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       S.
           IF L = "ZZZ" DISPLAY "ALPHANUMERIC Z"
           ELSE DISPLAY "ALPHANUMERIC NOT Z" END-IF.
           IF NL = N"ZZZ" DISPLAY "NATIONAL Z"
           ELSE DISPLAY "NATIONAL NOT Z" END-IF.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CCOL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CCOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CCOL.
       PROCEDURE DIVISION.
       M.
           INVOKE CCOL "NEW" RETURNING O.
           INVOKE O "SHOW".
           INVOKE CCOL "SHOWF".
           STOP RUN.
       END PROGRAM OBJCOL.
