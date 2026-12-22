      *>--- conformance-case
      *> id: GR-14_6_2_4-p2
      *> rules: [GR-14.6.2.4-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.2.4. Initial alphanumeric and national positions of
      *> object data. An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       CLASS-ID. CCOL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS REV FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A"
           ALPHABET NREV FOR NATIONAL IS N"Z" THRU N"A".
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC X(3) VALUE LOW-VALUE.
       01 NL PIC N(3) VALUE LOW-VALUE.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       S.
           DISPLAY "[" L "][" NL "]".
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
           STOP RUN.
       END PROGRAM OBJCOL.
